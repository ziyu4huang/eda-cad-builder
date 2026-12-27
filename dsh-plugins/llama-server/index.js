// @local/llama-server — Host half.
//
//   llama_server tool   status | start | stop | wake | pin | config | reload | ledger | events
//   /llama-server       the status summary as a human command
//   /api/llama-server.status    GET  -> { status, events, ledger }   (the sidebar page reads this)
//   /api/llama-server.control   POST { action, ...args } -> { status }  (the page's buttons)
//
// Everything here talks to the llama-srvd control port (default http://127.0.0.1:1237); the
// daemon owns the real state. The page, the tool and the command share one code path, so they
// can never disagree about what the server is doing.

import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

export const inject = ['tools']

const HERE = path.dirname(fileURLToPath(import.meta.url))
const LEDGER_DEFAULT = path.resolve(HERE, '../../_builds/llama-tuning/ledger.tsv')   // <repo>/dsh-plugins/llama-server -> <repo>/_builds

function json(value, status = 200) {
  return new Response(JSON.stringify(value), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8', 'cache-control': 'no-store' },
  })
}

/** HEAD keeps the status and headers but sends no body (the Fetch-route contract). */
async function forMethod(request, response) {
  if (request.method === 'GET') return response
  await response.body?.cancel()
  return new Response(null, { status: response.status, headers: response.headers })
}

export function resolveConfig(config = {}) {
  return {
    controlUrl: String(config.controlUrl ?? 'http://127.0.0.1:1237').replace(/\/$/, ''),
    ledgerPath: String(config.ledgerPath ?? LEDGER_DEFAULT),
  }
}

export function readLedger(file) {
  if (!fs.existsSync(file)) return { path: file, head: [], rows: [] }
  const [head, ...rows] = fs.readFileSync(file, 'utf8').trim().split('\n').map(l => l.split('\t'))
  return { path: file, head: head ?? [], rows: rows.map(r => Object.fromEntries(head.map((k, i) => [k, r[i] ?? '']))) }
}

export function summarize(s) {
  if (!s || !s.state) return 'llama-srvd is not reachable (is the launchd agent com.dsh.llama-srvd running? bin/install.sh)'
  const gb = (s.rssMB / 1024).toFixed(1)
  const lines = [`llama-server ${s.state}${s.hold && s.state !== 'ready' ? ' (stopped by you; requests get 503 until start)' : ''}${s.pinned ? ' · keep loaded' : ''} · ${s.conf?.alias ?? 'model'}`]
  if (s.state === 'ready') {
    lines.push(`  rss ${gb} GB · pid ${s.pid} · up ${Math.floor((s.upSec ?? 0) / 60)} min · in-flight ${s.inFlight}`)
    lines.push(`  gen ${s.tg ? `${s.tg.toFixed(0)} tok/s` : '-'} · prompt ${s.pp ? `${s.pp.toFixed(0)} tok/s` : '-'} · last ctx ${s.lastCtxTokens ?? '-'} tokens · cold start ${s.coldStartSec ?? '-'} s`)
  } else if (s.state === 'loading') {
    lines.push('  loading the model…')
  } else {
    lines.push(`  RAM released · wakes automatically on the next request${s.hold ? ' (currently held)' : ''} · last cold start ${s.coldStartSec ?? '-'} s`)
  }
  lines.push(`  idle unload after ${s.idleThresholdMin} min (setting ${s.idleMinSetting}, mem free ${s.memFreePct ?? '?'}%) · unloaded ${s.unloadCount}× · flags: ${s.conf?.extraFlags ?? '-'}`)
  if (s.loadError) lines.push(`  ⚠️ ${s.loadError}`)
  return lines.join('\n')
}

export function apply(ctx, config = {}) {
  const cfg = resolveConfig(config)

  async function ctl(p, method = 'GET', body) {
    const r = await fetch(`${cfg.controlUrl}${p}`, { method, body: body ? JSON.stringify(body) : undefined, headers: body ? { 'content-type': 'application/json' } : {}, signal: AbortSignal.timeout(900_000) })
    const text = await r.text()
    let data
    try { data = JSON.parse(text) } catch { data = { raw: text } }
    return { ok: r.ok, status: r.status, data }
  }

  async function control({ action, ...args } = {}) {
    switch (action) {
      case 'start': return ctl('/start', 'POST', {})
      case 'stop': return ctl('/stop', 'POST', {})
      case 'wake': return ctl('/wake', 'POST', {})
      case 'reload': return ctl('/reload', 'POST', {})
      case 'pin': return ctl('/config', 'POST', { PINNED: args.pinned === undefined ? true : !!args.pinned })
      case 'auto': return ctl('/config', 'POST', { HOLD: args.hold === undefined ? false : !!args.hold })
      case 'config': return ctl('/config', 'POST', args)
      default: return { ok: false, status: 400, data: { error: `unknown action ${String(action ?? '')}` } }
    }
  }

  async function snapshot() {
    const [status, events] = await Promise.all([ctl('/status'), ctl('/events?n=30')])
    return { status: status.ok ? status.data : null, events: events.ok ? events.data : [], ledger: readLedger(cfg.ledgerPath), controlUrl: cfg.controlUrl }
  }

  // ---- agent tool
  ctx.effect(() => ctx.tools.register({
    name: 'llama_server',
    host: 'independent',
    description:
      'Control and inspect the local llama-server backend (llama-srvd, the llamacpp/qwen4-gguf route): status (state, RAM, tok/s, idle policy, flags), start/stop/wake the model, pin it against idle unload, change the idle timeout, reload the config after editing ~/.config/llama-srvd/server.conf, and read the tuning ledger (every benchmark candidate with its verdict). Use status before dispatching to the local route to know whether the model is loaded (cold start is ~3 s warm) and use stop to release tens of GB of memory when the GPU is needed elsewhere.',
    parameters: {
      type: 'object',
      additionalProperties: false,
      required: ['action'],
      properties: {
        action: { type: 'string', enum: ['status', 'start', 'stop', 'wake', 'pin', 'config', 'reload', 'ledger', 'events'], description: 'status = state + RAM + speeds; start = load now (clears a manual stop); stop = unload and hold (requests get 503 until start); wake = start without clearing anything; pin = toggle keep-loaded (pinned); config = change idle policy (idleMin, pinned, hold); reload = re-read server.conf and restart; ledger = the tuning ledger rows; events = the daemon event log.' },
        pinned: { type: 'boolean', description: 'With action=pin/config: true = never idle-unload, false = normal idle policy.' },
        hold: { type: 'boolean', description: 'With action=config: true = do not wake on requests (manual stop), false = wake automatically.' },
        idleMin: { type: 'number', description: 'With action=config: minutes without a request before the model is unloaded (e.g. 5, 30, 120).' },
      },
    },
    isConcurrencySafe: () => true,
    timeoutMs: 900_000,
    output: {
      schema: {
        type: 'object',
        additionalProperties: false,
        required: ['ok', 'text'],
        properties: { ok: { type: 'boolean' }, text: { type: 'string' } },
      },
      render: (_args, value) => [{ type: 'text', text: value.text }],
    },
    async execute(args) {
      const action = String(args?.action ?? 'status')
      if (action === 'ledger') {
        const l = readLedger(cfg.ledgerPath)
        if (l.rows.length === 0) return { ok: true, text: `no ledger rows yet (${l.path})` }
        return { ok: true, text: [l.head.join('\t'), ...l.rows.map(r => l.head.map(k => r[k]).join('\t'))].join('\n') }
      }
      if (action === 'events') {
        const e = await ctl('/events?n=40')
        return { ok: e.ok, text: e.ok ? (e.data ?? []).join('\n') : `daemon unreachable at ${cfg.controlUrl}` }
      }
      if (action !== 'status') {
        const r = await control({ action, ...args })
        if (!r.ok) return { ok: false, text: `control ${action} failed: ${r.status} ${JSON.stringify(r.data).slice(0, 300)}` }
        return { ok: true, text: `${action} -> ${summarize(r.data)}` }
      }
      const s = await ctl('/status')
      return { ok: s.ok, text: s.ok ? summarize(s.data) : `llama-srvd unreachable at ${cfg.controlUrl} (launchd agent com.dsh.llama-srvd; install with dsh-plugins/llama-server/bin/install.sh)` }
    },
  }))

  // ---- human command
  const commands = ctx.get('commands')
  if (commands && typeof commands.register === 'function') {
    ctx.effect(() => commands.register({
      name: 'llama-server',
      description: 'Show the local llama-server backend status (state, RAM, speeds, idle policy, flags)',
      handler: async () => {
        try {
          const s = await ctl('/status')
          return { kind: s.ok ? 'success' : 'error', text: s.ok ? summarize(s.data) : `llama-srvd unreachable at ${cfg.controlUrl}` }
        } catch (error) {
          return { kind: 'error', text: `llama-server status failed: ${String(error?.message ?? error)}` }
        }
      },
    }))
  }

  // ---- Fetch routes for the page
  const connection = ctx.get('connection')
  if (connection?.fetch && typeof connection.fetch.register === 'function') {
    const routes = [
      {
        path: '/api/llama-server.status',
        methods: ['GET', 'HEAD'],
        requestBody: 'buffered',
        fetch: async request => {
          try { return await forMethod(request, json(await snapshot())) }
          catch (error) { return await forMethod(request, json({ error: String(error?.message ?? error) }, 500)) }
        },
      },
      {
        path: '/api/llama-server.control',
        methods: ['POST'],
        requestBody: 'buffered',
        fetch: async request => {
          try {
            let body = {}
            try { body = JSON.parse((await request.text()) || '{}') } catch { body = {} }
            const r = await control(body)
            if (!r.ok) return json({ error: `control ${body?.action} failed: ${r.status}`, detail: r.data }, r.status)
            const snap = await snapshot()
            return json({ ...snap, status: snap.status ?? r.data })
          } catch (error) { return json({ error: String(error?.message ?? error) }, 500) }
        },
      },
    ]
    for (const route of routes) {
      ctx.effect(() => {
        const dispose = connection.fetch.register(route)
        return () => Promise.resolve(dispose()).catch(() => {})
      })
    }
  }
}
