#!/usr/bin/env node
// llama-srvd — supervisor + on-demand TCP front for a local llama-server.
//
//   DSH provider  ──►  :1235 (public)   transparent TCP proxy  ──►  :1236 llama-server
//   menu bar / plugin ─► :1237 (control)  GET /status  POST /start /stop /pin /reload
//
// Guarantees the daemon exists for:
//   * background life: run under launchd (bin/install.sh), survives sessions and reboots
//   * idle RAM release: when no request has flowed for IDLE_MIN (IDLE_MIN_PRESSURED when
//     system free memory is low) and nothing is in flight and the server is not pinned,
//     llama-server is stopped and its tens of GB go back to the system
//   * on-demand cold start: the first connection after an idle stop is held open while
//     llama-server loads (~2 min), then piped through — the client never sees a refusal
//   * manual stop is honoured: POST /stop sets hold=true; requests then get a 503 instead
//     of waking the server, until POST /start clears the hold
//   * tuning loop: EXTRA_FLAGS in server.conf is the single place a promoted flag set
//     lands; POST /reload re-reads the file and restarts the server
//
// No dependencies: node:net for the data path (SSE passes through byte-for-byte),
// node:http only for the control port. Config: ~/.config/llama-srvd/server.conf,
// every KEY overridable with env SRVD_<KEY> (used by the alt-port tests).

import net from 'node:net';
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { spawn, execFile } from 'node:child_process';
import { loadConf, confPath, serverArgs } from './conf.mjs';

const VERSION = '0.1.0';
const CONF_PATH = confPath();

let conf = loadConf();
fs.mkdirSync(conf.LOG_DIR, { recursive: true });
const serverLog = path.join(conf.LOG_DIR, 'server.log');
const events = [];
const t0 = Date.now();

function log(msg) {
  const line = `${new Date().toISOString()} ${msg}`;
  events.push(line);
  if (events.length > 300) events.splice(0, events.length - 300);
  console.log(line);
}

const S = {
  state: 'unloaded', // unloaded | loading | ready | stopping
  hold: false,       // manual stop: do not wake on demand until /start
  pinned: false,     // "keep loaded": never idle-unload
  child: null, pid: 0,
  loading: null,     // in-flight load promise
  startedAt: 0, loadedAt: 0, lastActivity: Date.now(),
  inFlight: 0, coldStartSec: null, loadError: null,
  memFreePct: null, unloadCount: 0, lastUnload: null,
};

function httpGetJson(port, urlPath, timeoutMs = 2000) {
  return new Promise((resolve) => {
    const req = http.get({ host: '127.0.0.1', port, path: urlPath, timeout: timeoutMs }, (res) => {
      let body = '';
      res.on('data', (d) => { body += d; });
      res.on('end', () => resolve({ status: res.statusCode, body }));
    });
    req.on('timeout', () => { req.destroy(); resolve(null); });
    req.on('error', () => resolve(null));
  });
}

async function upstreamHealthy() {
  const r = await httpGetJson(conf.UPSTREAM_PORT, '/health');
  return !!(r && r.status === 200);
}

function waitMs(ms) { return new Promise((r) => setTimeout(r, ms)); }

async function start(reason) {
  if (S.child || S.loading) return S.loading;
  S.loading = (async () => {
    S.state = 'loading'; S.loadError = null; S.startedAt = Date.now();
    const t = Date.now();
    log(`load: begin (${reason})`);
    const args = serverArgs(conf);
    const out = fs.createWriteStream(serverLog, { flags: 'a' });
    out.write(`\n==== llama-srvd start ${new Date().toISOString()} (${reason}) ====\n${conf.LLAMA_SERVER_BIN} ${args.join(' ')}\n`);
    const child = spawn(conf.LLAMA_SERVER_BIN, args, { stdio: ['ignore', 'pipe', 'pipe'] });
    child.stdout.pipe(out, { end: false });
    child.stderr.pipe(out, { end: false });
    S.child = child; S.pid = child.pid;
    child.on('exit', (code, sig) => {
      S.child = null; S.pid = 0;
      if (S.state !== 'stopping') {
        S.state = 'unloaded';
        S.loadError = `llama-server exited unexpectedly (code=${code} sig=${sig})`;
        log(`load: ${S.loadError}`);
      }
    });
    const deadline = Date.now() + Number(conf.COLD_START_TIMEOUT_SEC) * 1000;
    while (Date.now() < deadline) {
      if (!S.child) break;                       // died during load
      if (await upstreamHealthy()) {
        S.state = 'ready'; S.loadedAt = Date.now(); S.coldStartSec = +((Date.now() - t) / 1000).toFixed(1);
        S.lastActivity = Date.now();
        log(`load: ready in ${S.coldStartSec}s (pid ${S.pid})`);
        return true;
      }
      await waitMs(1000);
    }
    if (S.child) { S.loadError = `cold start timed out after ${conf.COLD_START_TIMEOUT_SEC}s`; await stop(S.loadError); }
    return false;
  })();
  try { return await S.loading; } finally { S.loading = null; }
}

async function stop(reason) {
  const child = S.child;
  if (!child) { S.state = 'unloaded'; return; }
  S.state = 'stopping';
  const rssMB = await rssOf(child.pid);
  const t = Date.now();
  log(`stop: begin (${reason}, rss ${rssMB} MB)`);
  await new Promise((resolve) => {
    const killTimer = setTimeout(() => { try { child.kill('SIGKILL'); } catch {} }, 15000);
    child.once('exit', () => { clearTimeout(killTimer); resolve(); });
    try { child.kill('SIGTERM'); } catch { clearTimeout(killTimer); resolve(); }
  });
  S.child = null; S.pid = 0; S.state = 'unloaded';
  S.unloadCount += 1;
  S.lastUnload = { reason, at: new Date().toISOString(), secs: +((Date.now() - t) / 1000).toFixed(1), rssMB };
  log(`stop: done in ${S.lastUnload.secs}s`);
}

async function ensureLoaded(reason) {
  if (S.state === 'ready') return true;
  if (S.state === 'stopping') { while (S.state === 'stopping') await waitMs(500); }
  return start(reason);
}

// ---------- public data path: transparent TCP proxy with on-demand wake ----------
const proxy = net.createServer((client) => { handleClient(client).catch(() => client.destroy()); });

async function handleClient(client) {
  let settled = false, piped = false;
  const settle = () => { if (settled) return; settled = true; S.inFlight -= 1; S.lastActivity = Date.now(); };
  S.inFlight += 1;
  client.on('close', settle);
  const closedEarly = new Promise((r) => client.once('close', r));
  try {
    if (S.hold) {
      const body = JSON.stringify({ error: { type: 'server_stopped', message: 'llama-server was stopped manually; start it from the menu bar or POST http://127.0.0.1:' + conf.CONTROL_PORT + '/start' } });
      client.end(`HTTP/1.1 503 Service Unavailable\r\nContent-Type: application/json\r\nContent-Length: ${Buffer.byteLength(body)}\r\nConnection: close\r\n\r\n${body}`);
      return;
    }
    if (S.state !== 'ready') {
      const woke = Promise.race([ensureLoaded('on-demand'), closedEarly.then(() => 'gone')]);
      if ((await woke) === 'gone') return;
    }
    if (S.state !== 'ready') {
      const body = JSON.stringify({ error: { type: 'server_unavailable', message: S.loadError || 'llama-server not ready' } });
      client.end(`HTTP/1.1 503 Service Unavailable\r\nContent-Type: application/json\r\nContent-Length: ${Buffer.byteLength(body)}\r\nConnection: close\r\n\r\n${body}`);
      return;
    }
    const up = net.connect(Number(conf.UPSTREAM_PORT), '127.0.0.1');
    await new Promise((resolve, reject) => { up.once('connect', resolve); up.once('error', reject); });
    up.on('close', settle); up.on('error', settle);
    client.pipe(up); up.pipe(client);
    up.setNoDelay(true); client.setNoDelay(true);
    piped = true;
  } catch (e) {
    try { client.destroy(); } catch {}
  } finally {
    if (!piped) settle();
  }
}

// ---------- housekeeping: memory pressure + idle unload ----------
async function rssOf(pid) {
  if (!pid) return 0;
  return new Promise((resolve) => execFile('ps', ['-o', 'rss=', '-p', String(pid)], (err, out) => resolve(err ? 0 : Math.round(Number(out.trim()) / 1024))));
}

function sampleMemory() {
  execFile('memory_pressure', ['-Q'], (err, out) => {
    const m = /free percentage:\s*(\d+)%/.exec(out || '');
    if (!err && m) S.memFreePct = Number(m[1]);
  });
}

function idleThresholdMin() {
  return (S.memFreePct !== null && S.memFreePct < Number(conf.MEM_FREE_PRESSURED_PCT))
    ? Number(conf.IDLE_MIN_PRESSURED) : Number(conf.IDLE_MIN);
}

setInterval(sampleMemory, 60_000); sampleMemory();
setInterval(() => {
  if (S.state !== 'ready' || S.pinned || S.inFlight > 0) return;
  const idleMin = (Date.now() - S.lastActivity) / 60_000;
  if (idleMin >= idleThresholdMin()) stop(`idle ${idleMin.toFixed(1)} min, mem free ${S.memFreePct ?? '?'}%`).catch(() => {});
}, 30_000);

// ---------- control plane (menu bar app, DSH plugin, curl) ----------
function lastSpeeds() {
  try {
    const fd = fs.openSync(serverLog, 'r');
    const size = fs.fstatSync(fd).size; const len = Math.min(size, 16384);
    const buf = Buffer.alloc(len); fs.readSync(fd, buf, 0, len, size - len); fs.closeSync(fd);
    const tail = buf.toString('utf8');
    let tg = null, pp = null, ctx = null, m;
    const reTg = /tg = +([\d.]+) t\/s/g; while ((m = reTg.exec(tail))) tg = Number(m[1]);
    const reEval = /eval time = [^\n]*?, *([\d.]+) tokens per second/g; while ((m = reEval.exec(tail))) tg = Number(m[1]);
    const rePp = /prompt eval time = [^\n]*?, *([\d.]+) tokens per second/g; while ((m = rePp.exec(tail))) pp = Number(m[1]);
    const reCtx = /stop processing: n_tokens = (\d+)/g; while ((m = reCtx.exec(tail))) ctx = Number(m[1]);
    return { tg, pp, lastCtxTokens: ctx };
  } catch { return { tg: null, pp: null, lastCtxTokens: null }; }
}

async function status() {
  const idleMin = (Date.now() - S.lastActivity) / 60_000;
  return {
    version: VERSION,
    state: S.state, hold: S.hold, pinned: S.pinned,
    pid: S.pid, rssMB: S.state === 'ready' ? await rssOf(S.pid) : 0,
    coldStartSec: S.coldStartSec, loadedAt: S.loadedAt || null, upSec: S.loadedAt ? Math.round((Date.now() - S.loadedAt) / 1000) : 0,
    inFlight: S.inFlight, idleMin: +idleMin.toFixed(1), idleThresholdMin: idleThresholdMin(), idleMinSetting: Number(conf.IDLE_MIN),
    memFreePct: S.memFreePct, unloadCount: S.unloadCount, lastUnload: S.lastUnload, loadError: S.loadError,
    ...lastSpeeds(),
    conf: { model: path.basename(conf.MODEL), alias: conf.ALIAS, ctx: conf.CTX, parallel: conf.PARALLEL, extraFlags: conf.EXTRA_FLAGS,
      mmproj: !!conf.MMPROJ, listenPort: Number(conf.LISTEN_PORT), upstreamPort: Number(conf.UPSTREAM_PORT), controlPort: Number(conf.CONTROL_PORT),
      confPath: CONF_PATH, serverLog },
    daemonUpSec: Math.round((Date.now() - t0) / 1000),
  };
}

function readBody(req) {
  return new Promise((resolve) => { let b = ''; req.on('data', (d) => { b += d; if (b.length > 65536) req.destroy(); }); req.on('end', () => resolve(b)); });
}

const control = http.createServer(async (req, res) => {
  const send = (code, obj) => {
    const body = JSON.stringify(obj, null, 2);
    res.writeHead(code, { 'Content-Type': 'application/json', 'Access-Control-Allow-Origin': '*', 'Cache-Control': 'no-store' });
    res.end(body);
  };
  const url = new URL(req.url, 'http://x');
  try {
    if (req.method === 'GET' && url.pathname === '/status') return send(200, await status());
    if (req.method === 'GET' && url.pathname === '/events') return send(200, events.slice(-Number(url.searchParams.get('n') || 50)));
    if (req.method === 'GET' && url.pathname === '/health') return send(200, { ok: true, state: S.state });
    if (req.method === 'POST' && url.pathname === '/start') { S.hold = false; await start('manual-start'); return send(200, await status()); }
    if (req.method === 'POST' && url.pathname === '/stop') { S.hold = true; await stop('manual-stop'); return send(200, await status()); }
    if (req.method === 'POST' && url.pathname === '/pin') { S.pinned = /"pinned"\s*:\s*true/.test(await readBody(req)); log(`pin: ${S.pinned}`); return send(200, await status()); }
    if (req.method === 'POST' && url.pathname === '/reload') { conf = loadConf(); await stop('reload'); S.hold = false; await start('reload'); return send(200, await status()); }
    if (req.method === 'POST' && url.pathname === '/wake') { S.hold = false; await start('wake'); return send(200, await status()); }
    if (req.method === 'POST' && url.pathname === '/config') {
      const body = JSON.parse((await readBody(req)) || '{}');
      const live = ['IDLE_MIN', 'IDLE_MIN_PRESSURED', 'MEM_FREE_PRESSURED_PCT', 'PINNED', 'HOLD'];
      const changed = {};
      for (const k of live) if (k in body) {
        if (k === 'PINNED') { S.pinned = !!body[k]; changed[k] = S.pinned; continue; }
        if (k === 'HOLD') { S.hold = !!body[k]; changed[k] = S.hold; continue; }
        conf[k] = String(body[k]); changed[k] = conf[k];
      }
      if (fs.existsSync(CONF_PATH)) {                 // persist so a daemon restart keeps the choice
        let txt = fs.readFileSync(CONF_PATH, 'utf8');
        for (const k of Object.keys(changed)) {
          if (k === 'PINNED' || k === 'HOLD') continue;
          txt = new RegExp(`^${k}=.*$`, 'm').test(txt) ? txt.replace(new RegExp(`^${k}=.*$`, 'm'), `${k}=${changed[k]}`) : `${txt}\n${k}=${changed[k]}\n`;
        }
        fs.writeFileSync(CONF_PATH, txt);
      }
      log(`config: ${JSON.stringify(changed)}`);
      return send(200, await status());
    }
    send(404, { error: 'unknown route' });
  } catch (e) { send(500, { error: String(e && e.stack || e) }); }
});

// ---------- lifecycle ----------
proxy.on('error', (e) => { log(`proxy error: ${e.message}`); process.exit(1); });
control.on('error', (e) => { log(`control error: ${e.message}`); process.exit(1); });

proxy.listen(Number(conf.LISTEN_PORT), '127.0.0.1', () => log(`proxy listening 127.0.0.1:${conf.LISTEN_PORT} -> ${conf.UPSTREAM_PORT}`));
control.listen(Number(conf.CONTROL_PORT), '127.0.0.1', () => log(`control listening 127.0.0.1:${conf.CONTROL_PORT}`));

for (const sig of ['SIGTERM', 'SIGINT', 'SIGHUP']) {
  process.on(sig, async () => { log(`daemon: ${sig}`); await stop(`daemon-${sig}`).catch(() => {}); process.exit(0); });
}
process.on('exit', () => { if (S.child) { try { S.child.kill('SIGTERM'); } catch {} } });
log(`llama-srvd ${VERSION} up (conf ${CONF_PATH})`);
if (conf.PRELOAD === '1') start('preload').catch((e) => log(`preload failed: ${e}`));
