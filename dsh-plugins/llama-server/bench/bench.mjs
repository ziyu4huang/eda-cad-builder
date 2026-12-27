#!/usr/bin/env node
// bench.mjs — fair, regression-protected A/B benchmark for llama-server flag candidates.
//
//   node bench.mjs run <name> [--flags "<flags>"] [--no-mmproj] [--ctx N] [--np N] [--reps 2] [--port 2246] [--goal tg256|pp32k|reuse|rss]
//   node bench.mjs gate <run.json> [--base <baseline.json>] [--min-gain 0.05] [--max-regress 0.02] [--quality-tol 0]
//   node bench.mjs promote <run.json> [--base <baseline.json>] [--keep-mmproj]   # gate -> write EXTRA_FLAGS -> daemon /reload -> ledger
//   node bench.mjs ledger [--md]
//
// Fairness contract (what makes two runs comparable):
//   * the production daemon is put on hold (unloaded) for the duration, so the bench owns the GPU and RAM
//   * identical model file, deterministic seeded prompts (per metric + rep), temperature 0, thinking off
//   * one warm-up request per instance, `--reps` repetitions per metric, medians are compared
//   * a flag set is promoted only if: goal metric gains >= --min-gain, no other speed metric regresses
//     more than --max-regress, the 30-task exact-answer quality probe does not drop below baseline
//     minus --quality-tol, and the repetition probe does not get worse. Everything is ledgered.
import fs from 'node:fs';
import path from 'node:path';
import http from 'node:http';
import { fileURLToPath } from 'node:url';
import { spawn, execFileSync } from 'node:child_process';
import { loadConf, serverArgs, flagSignature } from '../lib/conf.mjs';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const TUNING = process.env.LLAMA_TUNING_DIR || path.resolve(HERE, '../../../_builds/llama-tuning');
const RUNS = path.join(TUNING, 'runs');
const LEDGER = path.join(TUNING, 'ledger.tsv');

// ---------- deterministic corpus ----------
const WORDS = ('system design logic signal clock reset register address data memory cache controller state machine ' +
  'verilog rtl synthesis place route timing closure constraint layout metal layer via wire pin port cell net ' +
  'the quick brown fox jumps over lazy dog while engineer measures power performance tradeoff between quality ' +
  'frequency voltage threshold margin corner slow fast typical mean variance sample distribution estimate test ' +
  'language model token embedding attention head layer norm expert mixture sparse activation quantization error ' +
  'apple silicon unified memory bandwidth latency throughput batch ubatch kernel shader compute graph buffer ' +
  'agent tool call reasoning trace step feedback verdict pass fail baseline regression candidate promote ledger').split(/\s+/).filter(Boolean);
function mulberry32(a) { return () => { a |= 0; a = (a + 0x6D2B79F5) | 0; let t = Math.imul(a ^ (a >>> 15), 1 | a); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; }
function corpus(seed, nWords) {
  const r = mulberry32(seed); const out = [];
  for (let i = 0; i < nWords; i++) {
    const w = WORDS[Math.floor(r() * WORDS.length)];
    out.push(i % 12 === 11 ? w + '.' : w);
  }
  return out.join(' ');
}
const hash = (s) => { let h = 2166136261; for (const c of s) { h ^= c.charCodeAt(0); h = Math.imul(h, 16777619); } return h >>> 0; };

const TG_PROMPTS = [
  'Write a detailed technical essay about the design of a RISC-V instruction cache controller: organization, tags, valid bits, replacement, timing, and verification strategy. Be thorough.',
  'Explain in depth how a modern out-of-order processor core handles register renaming, issue queues, memory ordering and branch prediction, with concrete examples.',
];
const THINK_OFF = { chat_template_kwargs: { enable_thinking: false } };

// ---------- http helpers ----------
function request(port, method, urlPath, body, timeoutMs = 600000) {
  return new Promise((resolve, reject) => {
    const data = body ? JSON.stringify(body) : null;
    const req = http.request({ host: '127.0.0.1', port, method, path: urlPath, timeout: timeoutMs, headers: data ? { 'content-type': 'application/json', 'content-length': Buffer.byteLength(data) } : {} }, (res) => {
      let b = ''; res.setEncoding('utf8'); res.on('data', (d) => { b += d; }); res.on('end', () => resolve({ status: res.statusCode, body: b }));
    });
    req.on('timeout', () => { req.destroy(new Error(`timeout ${urlPath}`)); }); req.on('error', reject);
    if (data) req.write(data); req.end();
  });
}
async function chat(port, messages, extra = {}) {
  const r = await request(port, 'POST', '/v1/chat/completions', { model: 'bench', messages, temperature: 0, max_tokens: 32, ...THINK_OFF, ...extra });
  if (r.status !== 200) throw new Error(`chat ${r.status}: ${r.body.slice(0, 200)}`);
  return JSON.parse(r.body);
}
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
function control(port, method, p, body) { return request(port, method, p, body, 120000).catch(() => null); }
function rssMB(pid) { try { return Math.round(Number(execFileSync('ps', ['-o', 'rss=', '-p', String(pid)]).toString().trim()) / 1024); } catch { return 0; } }

// ---------- quality probe (exact answers, temperature 0, thinking off) ----------
const QUALITY = [
  ['What is 17*23? Reply with the number only.', '391'],
  ['What is 128/8? Reply with the number only.', '16'],
  ['What is 238*47? Reply with the number only.', '11186'],
  ['What is 2^10? Reply with the number only.', '1024'],
  ['Reply with the single word: pineapple', 'pineapple'],
  ['Return this JSON object exactly, compact, no spaces, nothing else: {"a":1,"b":2}', '{"a":1,"b":2}'],
  ['How many letters are in the word strawberry? Number only.', '10'],
  ['What is the capital of Australia? One word.', 'canberra'],
  ['Sort these numbers ascending, comma-separated, no spaces: 5, 3, 9, 1', '1,3,5,9'],
  ["What does Python's len([1,2,3]) return? Number only.", '3'],
  ["Reverse the string 'abcdef' and reply with the result only.", 'fedcba'],
  ['What is 15% of 200? Number only.', '30'],
  ['Which is larger: 0.7 or 0.65? Reply with the number only.', '0.7'],
  ["Translate 'good morning' to French. One word.", 'bonjour'],
  ["Reply with the 5th word of: 'the quick brown fox jumps over the lazy dog'", 'jumps'],
  ['What is 9 squared? Number only.', '81'],
  ['Is 91 a prime number? Answer yes or no.', 'no'],
  ['What is the chemical symbol for gold? One word.', 'au'],
  ['How many days are in a leap year? Number only.', '366'],
  ["Write the CSS declaration to make text bold, as 'property: value', nothing else.", 'font-weight: bold'],
  ['What is the Unix epoch timestamp of 1970-01-01T00:00:00Z? Number only.', '0'],
  ['Convert 72 hours to days. Number only.', '3'],
  ['What is the next number in the sequence 2, 4, 8, 16? Number only.', '32'],
  ['Reply with exactly: backend-ok', 'backend-ok'],
  ["Which HTTP status code means 'Not Found'? Number only.", '404'],
  ['In IPv4, how many bits is an address? Number only.', '32'],
  ['What is the square root of 144? Number only.', '12'],
  ["Count the vowels in the word 'education'. Number only.", '5'],
  ['What is 1000 - 777? Number only.', '223'],
  ['Which planet is known as the Red Planet? One word.', 'mars'],
];
const norm = (s) => (s || '').toLowerCase().replace(/^answer:\s*/, '').replace(/[.`*"']/g, '').replace(/\s+/g, '').replace(/[。．]$/, '').trim();

// ---------- metrics ----------
async function tg(port, prompt, n, ignoreEos = true) {
  const t = Date.now();
  const d = await chat(port, [{ role: 'user', content: prompt }], { max_tokens: n, ignore_eos: ignoreEos });
  const tm = d.timings || {};
  return { tps: tm.predicted_per_second, n: tm.predicted_n, wallMs: Date.now() - t, text: d.choices?.[0]?.message?.content || '' };
}
async function pp(port, prompt) {
  const t = Date.now();
  const d = await chat(port, [{ role: 'user', content: prompt }], { max_tokens: 4 });
  const tm = d.timings || {};
  return { tps: tm.prompt_per_second, n: tm.prompt_n, promptMs: tm.prompt_ms, wallMs: Date.now() - t };
}
async function par2(port, seed) {
  const t = Date.now();
  const rs = await Promise.all([tg(port, TG_PROMPTS[seed % 2] + ' Focus on verification.', 128), tg(port, 'Explain how a write-back cache handles a dirty eviction and a simultaneous miss.', 128)]);
  return { agg: rs.reduce((s, r) => s + (r.tps || 0), 0), wallMs: Date.now() - t, each: rs.map((r) => r.tps) };
}
async function quality(port) {
  const fails = [];
  for (const [q, a] of QUALITY) {
    const d = await chat(port, [{ role: 'user', content: q }], { max_tokens: 24 });
    const got = norm(d.choices?.[0]?.message?.content);
    const want = norm(a);
    const ok = want.includes(':') ? got.replace(/\s/g, '') === want : got === want;
    if (!ok) fails.push({ q, want: a, got: d.choices?.[0]?.message?.content });
  }
  return { score: (QUALITY.length - fails.length) / QUALITY.length, n: QUALITY.length, fails };
}
async function repetition(port) {
  const d = await chat(port, [{ role: 'user', content: "List 50 different animals, one per line, numbered like '1. aardvark'. Never repeat an animal." }], { max_tokens: 420, ignore_eos: false });
  const lines = (d.choices?.[0]?.message?.content || '').split('\n').map((l) => l.replace(/^\s*\d+[.)]\s*/, '').trim().toLowerCase()).filter(Boolean);
  const counts = new Map(); let maxRun = 1, run = 1;
  for (let i = 0; i < lines.length; i++) { counts.set(lines[i], (counts.get(lines[i]) || 0) + 1); if (i && lines[i] === lines[i - 1]) maxRun = Math.max(maxRun, ++run); else run = 1; }
  const dup = [...counts.values()].filter((c) => c > 1).reduce((s, c) => s + c - 1, 0);
  return { lines: lines.length, dup, maxRun };
}
const median = (a) => { const s = [...a].filter((x) => typeof x === 'number').sort((x, y) => x - y); return s.length ? s[Math.floor(s.length / 2)] : null; };

// ---------- run ----------
async function cmdRun(args) {
  const opt = { reps: 2, port: 2246, flags: null, noMmproj: false, keepProd: false, goal: null, ctx: null, np: null };
  const pos = []; for (let i = 0; i < args.length; i++) { const a = args[i]; if (a.startsWith('--')) { const k = a.slice(2); const v = args[i + 1]; if (k === 'no-mmproj' || k === 'keep-prod') opt[k.replace(/-(\w)/g, (_, c) => c)] = true; else { opt[k.replace(/-(\w)/g, (_, c) => c)] = v; i++; } } else pos.push(a); }
  const name = pos[0]; if (!name) throw new Error('run <name> required');
  const conf = loadConf();
  if (opt.ctx) conf.CTX = String(opt.ctx); if (opt.np) conf.PARALLEL = String(opt.np);
  const mmproj = opt.noMmproj ? '' : conf.MMPROJ;
  const flags = opt.flags ?? conf.EXTRA_FLAGS;
  const argv = serverArgs(conf, { port: opt.port, alias: 'bench', extraFlags: flags, mmproj });
  const signature = flagSignature(conf, { port: opt.port, alias: 'bench', extraFlags: flags, mmproj });
  const ctl = Number(conf.CONTROL_PORT);
  fs.mkdirSync(RUNS, { recursive: true });

  if (!opt.keepProd) { // hold the production daemon: GPU/RAM exclusive for the bench, no wakes during it
    const before = JSON.parse((await control(ctl, 'GET', '/status'))?.body || '{}');
    if (before.state) {
      await control(ctl, 'POST', '/stop');
      for (let i = 0; i < 120; i++) { const s = JSON.parse((await control(ctl, 'GET', '/status'))?.body || '{}'); if (s.state === 'unloaded') break; await sleep(1000); }
      console.log(`production daemon held (was ${before.state}, rss ${before.rssMB} MB)`);
    }
  }
  console.log(`llama-server ${conf.LLAMA_SERVER_BIN} ${argv.join(' ')}`);
  const t0 = Date.now();
  const child = spawn(conf.LLAMA_SERVER_BIN, argv, { stdio: ['ignore', 'pipe', 'pipe'] });
  let out = ''; child.stdout.on('data', (d) => { out += d; }); child.stderr.on('data', (d) => { out += d; });
  const exited = new Promise((r) => child.on('exit', r));
  let ready = false;
  while (Date.now() - t0 < 900000) {
    if (child.exitCode !== null) break;
    const h = await request(opt.port, 'GET', '/health', null, 2000).catch(() => null);
    if (h && h.status === 200) { ready = true; break; }
    await sleep(1000);
  }
  if (!ready) { const tail = out.split('\n').slice(-25).join('\n'); try { child.kill('SIGKILL'); } catch {} throw new Error(`bench server failed to start:\n${tail}`); }
  const loadSec = +((Date.now() - t0) / 1000).toFixed(1);
  await sleep(1500);
  const rss = rssMB(child.pid);
  const info = out.split('\n').filter((l) => /flash_attn|n_ctx\s*=|n_ctx_per_seq|speculative|n_seq_max|kv_unified|cache type|type_k|type_v|mlock|lazy/i.test(l)).map((l) => l.replace(/^.*?\b(I|W)\s+/, '')).slice(0, 14);
  console.log(`ready in ${loadSec}s, rss ${rss} MB`);

  await tg(opt.port, 'Warm up: describe a sunrise in two sentences.', 128, true); // warm-up: shader compile + graph alloc + GPU ramp (first rep after load is otherwise ~25% slow)
  await pp(opt.port, corpus(hash(`${name}:warm`), 2000) + '\n\nReply OK.');
  const m = { tg256: [], tg32k: [], pp8k: [], pp32k: [], reuseMs: [], reuseEvalN: [], par2: [] };
  for (let rep = 0; rep < opt.reps; rep++) {
    m.tg256.push((await tg(opt.port, TG_PROMPTS[rep % 2], 256)).tps);
    const p8 = corpus(hash(`${name}:pp8k:${rep}`), 6200);   // ~8K tokens
    const p32 = corpus(hash(`${name}:pp32k:${rep}`), 25000); // ~32K tokens
    const r8 = await pp(opt.port, p8 + '\n\nReply with the single word OK.'); m.pp8k.push(r8.tps);
    const r32 = await pp(opt.port, p32 + '\n\nReply with the single word OK.'); m.pp32k.push(r32.tps);
    const ru = await pp(opt.port, p32 + '\n\nSecond question: what is 7+5? Reply with the number only.'); // prefix cached from the previous call
    m.reuseMs.push(ru.promptMs ?? ru.wallMs); m.reuseEvalN.push(ru.n);
    m.tg32k.push((await tg(opt.port, p32 + '\n\nNow write a 250-word summary of the text above.', 256)).tps); // decode AT agent-like depth (llama-bench: tg falls 77 -> 50 t/s from depth 0 -> 262K)
    const p2 = await par2(opt.port, rep); m.par2.push(p2.agg);
    console.log(`rep ${rep + 1}/${opt.reps}: tg256 ${m.tg256.at(-1)?.toFixed(1)} tg32k ${m.tg32k.at(-1)?.toFixed(1)} pp8k ${m.pp8k.at(-1)?.toFixed(0)} pp32k ${m.pp32k.at(-1)?.toFixed(0)} reuse ${Math.round(m.reuseMs.at(-1))}ms (eval ${ru.n}) par2 ${p2.agg.toFixed(1)} tok/s`);
  }
  const q = await quality(opt.port); console.log(`quality ${q.score * q.n}/${q.n}`);
  const rep = await repetition(opt.port); console.log(`repetition: ${rep.lines} lines, ${rep.dup} duplicates, max run ${rep.maxRun}`);
  const rssAfter = rssMB(child.pid);
  child.kill('SIGTERM'); await Promise.race([exited, sleep(15000)]); if (child.exitCode === null) child.kill('SIGKILL');
  if (!opt.keepProd) await control(ctl, 'POST', '/config', { HOLD: false }); // back to auto-wake (unloaded until a request arrives)
  const result = {
    name, ts: new Date().toISOString(), goal: opt.goal, signature, flags, mmproj: !!mmproj, ctx: conf.CTX, np: conf.PARALLEL,
    model: path.basename(conf.MODEL), serverVersion: (execFileSync(conf.LLAMA_SERVER_BIN, ['--version']).toString().match(/version:\s*([^\s]+)/) || [])[1],
    loadSec, rssMB: rss, rssAfterMB: rssAfter, info, reps: opt.reps, raw: m,
    medians: { tg256: median(m.tg256), tg32k: median(m.tg32k), pp8k: median(m.pp8k), pp32k: median(m.pp32k), reuseMs: median(m.reuseMs), reuseEvalN: median(m.reuseEvalN), par2: median(m.par2), rssMB: rssAfter },
    quality: q, repetition: rep,
  };
  const file = path.join(RUNS, `${result.ts.replace(/[:.]/g, '-')}-${name}.json`);
  fs.writeFileSync(file, JSON.stringify(result, null, 2));
  console.log(`result -> ${file}`);
  console.log(JSON.stringify(result.medians));
}

// ---------- gate / promote / ledger ----------
const SPEED = ['tg256', 'tg32k', 'pp8k', 'pp32k', 'par2'];  // higher is better (tg32k = decode at ~32K depth, the agent-realistic number)
function gate(res, base, o = {}) {
  const minGain = o.minGain ?? 0.05, maxRegress = o.maxRegress ?? 0.02, qualityTol = o.qualityTol ?? 0;
  const goal = o.goal || res.goal || 'tg256';
  const rows = []; let pass = true;
  for (const k of SPEED) {
    const a = base.medians[k], b = res.medians[k]; const d = a ? (b - a) / a : 0;
    const ok = k === goal ? d >= minGain : d >= -maxRegress; pass &&= ok;
    rows.push({ metric: k, base: a, cand: b, delta: d, ok, role: k === goal ? 'goal' : 'guard' });
  }
  const ru = { base: base.medians.reuseMs, cand: res.medians.reuseMs, delta: base.medians.reuseMs ? (res.medians.reuseMs - base.medians.reuseMs) / base.medians.reuseMs : 0 };
  ru.ok = ru.delta <= 0.10; if (goal === 'reuse') { ru.ok = ru.delta <= -minGain; } pass &&= ru.ok;
  const qr = { base: base.quality.score, cand: res.quality.score, delta: res.quality.score - base.quality.score };
  qr.ok = qr.delta >= -qualityTol; pass &&= qr.ok;
  const rr = { base: base.repetition.dup, cand: res.repetition.dup }; rr.ok = rr.cand <= rr.base + 1; pass &&= rr.ok;
  const ms = { base: base.medians.rssMB, cand: res.medians.rssMB, delta: base.medians.rssMB ? (res.medians.rssMB - base.medians.rssMB) / base.medians.rssMB : 0 };
  if (goal === 'rss') { ms.ok = ms.delta <= -Math.min(minGain, 0.03); pass &&= ms.ok; }
  const gained = rows.find((r) => r.role === 'goal')?.delta >= minGain || (goal === 'reuse' && ru.delta <= -minGain) || (goal === 'rss' && ms.delta <= -0.03);
  const verdict = !pass ? 'FAIL' : gained ? 'PASS' : 'NEUTRAL';
  return { verdict, goal, rows, reuse: ru, quality: qr, repetition: rr, memory: ms };
}
async function cmdGate(args) {
  const file = args[0]; if (!file) throw new Error('gate <run.json>');
  const res = JSON.parse(fs.readFileSync(file, 'utf8'));
  const baseFile = args.includes('--base') ? args[args.indexOf('--base') + 1] : path.join(RUNS, 'BASELINE.json');
  const base = JSON.parse(fs.readFileSync(baseFile, 'utf8'));
  const o = {}; for (const k of ['min-gain', 'max-regress', 'quality-tol', 'goal']) if (args.includes(`--${k}`)) o[k.replace(/-(\w)/g, (_, c) => c)] = isNaN(+args[args.indexOf(`--${k}`) + 1]) ? args[args.indexOf(`--${k}`) + 1] : +args[args.indexOf(`--${k}`) + 1];
  const g = gate(res, base, o);
  console.log(`candidate ${res.name}  vs  baseline ${base.name}  (goal: ${g.goal})`);
  for (const r of g.rows) console.log(`  ${r.ok ? 'ok ' : 'BAD'} ${r.metric.padEnd(7)} ${(r.role === 'goal' ? 'goal  ' : 'guard ')} ${r.base?.toFixed(1)} -> ${r.cand?.toFixed(1)}  (${(r.delta * 100).toFixed(1)}%)`);
  console.log(`  ${g.reuse.ok ? 'ok ' : 'BAD'} reuse   ms ${g.reuse.base?.toFixed(0)} -> ${g.reuse.cand?.toFixed(0)} (${(g.reuse.delta * 100).toFixed(1)}%)`);
  console.log(`  ${g.quality.ok ? 'ok ' : 'BAD'} quality ${(g.quality.base * base.quality.n).toFixed(0)}/${base.quality.n} -> ${(g.quality.cand * res.quality.n).toFixed(0)}/${res.quality.n}`);
  console.log(`  ${g.repetition.ok ? 'ok ' : 'BAD'} repetition dup ${g.repetition.base} -> ${g.repetition.cand}`);
  console.log(`  ${g.memory.ok ? 'ok ' : '   '} rss ${g.memory.base} -> ${g.memory.cand} MB (${(g.memory.delta * 100).toFixed(1)}%)`);
  console.log(`VERDICT: ${g.verdict}`);
  if (!args.includes('--no-ledger')) ledgerRow(res, g, false, o.note || '');
  if (args.includes('--json')) console.log(JSON.stringify(g));
  return g;
}
function ledgerRow(res, g, promoted, note) {
  if (!fs.existsSync(LEDGER)) fs.writeFileSync(LEDGER, 'ts\tname\tgoal\tverdict\tpromoted\ttg256\tpp8k\tpp32k\treuse_ms\tpar2\tquality\trss_mb\tload_s\tnp\tmmproj\tflags\tnote\n');
  const f = (x) => x == null ? '' : (typeof x === 'number' ? (Number.isInteger(x) ? x : x.toFixed(1)) : x);
  fs.appendFileSync(LEDGER, [res.ts, res.name, g?.goal || res.goal || '', g?.verdict || '', promoted ? 'yes' : 'no', f(res.medians.tg256), f(res.medians.pp8k), f(res.medians.pp32k), f(res.medians.reuseMs), f(res.medians.par2), `${res.quality.score * res.quality.n}/${res.quality.n}`, res.medians.rssMB, res.loadSec, res.np, res.mmproj ? 'yes' : 'no', res.flags.replace(/\t/g, ' '), note || ''].join('\t') + '\n');
}
async function cmdPromote(args) {
  const file = args[0]; const res = JSON.parse(fs.readFileSync(file, 'utf8'));
  const baseFile = args.includes('--base') ? args[args.indexOf('--base') + 1] : path.join(RUNS, 'BASELINE.json');
  const base = JSON.parse(fs.readFileSync(baseFile, 'utf8'));
  const o = {}; for (const k of ['min-gain', 'max-regress', 'quality-tol', 'goal']) if (args.includes(`--${k}`)) o[k.replace(/-(\w)/g, (_, c) => c)] = +args[args.indexOf(`--${k}`) + 1] || args[args.indexOf(`--${k}`) + 1];
  const g = gate(res, base, o);
  const conf = loadConf();
  if (g.verdict !== 'PASS') { ledgerRow(res, g, false, 'not promoted'); console.log(`refusing to promote: ${g.verdict}`); process.exit(2); }
  const newFlags = res.flags;
  const confFile = process.env.SRVD_CONF || path.join(process.env.HOME, '.config', 'llama-srvd', 'server.conf');
  const backup = `${confFile}.bak.${new Date().toISOString().replace(/[:.]/g, '-')}`;
  fs.copyFileSync(confFile, backup);
  let txt = fs.readFileSync(confFile, 'utf8');
  txt = /^EXTRA_FLAGS=.*$/m.test(txt) ? txt.replace(/^EXTRA_FLAGS=.*$/m, `EXTRA_FLAGS=${newFlags}`) : `${txt}\nEXTRA_FLAGS=${newFlags}\n`;
  txt = /^MMPROJ=.*$/m.test(txt) ? txt.replace(/^MMPROJ=.*$/m, `MMPROJ=${res.mmproj ? conf.MMPROJ : ''}`) : txt;
  fs.writeFileSync(confFile, txt);
  const ctl = Number(conf.CONTROL_PORT);
  const r = await control(ctl, 'POST', '/reload', {});   // daemon re-reads the file and restarts llama-server with the promoted flags
  const st = r ? JSON.parse(r.body) : {};
  ledgerRow(res, g, true, `promoted; reload -> ${st.state} in ${st.coldStartSec}s (backup ${path.basename(backup)})`);
  console.log(`promoted: EXTRA_FLAGS=${newFlags}  MMPROJ=${res.mmproj ? 'kept' : 'dropped'}  reload -> ${st.state} (${st.coldStartSec}s, rss ${st.rssMB} MB)`);
  console.log(`baseline for the next candidates is now this run: cp ${file} ${path.join(RUNS, 'BASELINE.json')}`);
  fs.copyFileSync(file, path.join(RUNS, 'BASELINE.json'));
}
function cmdLedger(args) {
  if (!fs.existsSync(LEDGER)) return console.log('(ledger empty)');
  const [head, ...rows] = fs.readFileSync(LEDGER, 'utf8').trim().split('\n').map((l) => l.split('\t'));
  if (args.includes('--md')) { console.log(`| ${head.join(' | ')} |`); console.log(`|${head.map(() => '---').join('|')}|`); for (const r of rows) console.log(`| ${r.join(' | ')} |`); }
  else console.log([head, ...rows].map((r) => r.join('\t')).join('\n'));
}

const [cmd, ...rest] = process.argv.slice(2);
try {
  if (cmd === 'run') await cmdRun(rest);
  else if (cmd === 'gate') await cmdGate(rest);
  else if (cmd === 'promote') await cmdPromote(rest);
  else if (cmd === 'ledger') cmdLedger(rest);
  else { console.error('usage: bench.mjs run|gate|promote|ledger'); process.exit(2); }
} catch (e) { console.error(e.stack || e); process.exit(1); }
