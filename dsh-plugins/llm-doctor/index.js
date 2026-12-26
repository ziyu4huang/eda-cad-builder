// @local/llm-doctor — Host half.
//
//   llm_doctor tool   run | latest | history | config (the agent's entry point)
//   /llm-doctor       the same verdict as a human command: /llm-doctor [deep]
//   /api/llm-doctor.* authenticated Fetch routes the sidebar page reads
//
// One operation, three callers: every path calls run() below, so the page, the
// tool and the command can never disagree about a verdict.

import path from 'node:path'
import { collectFacts, resolveConfig } from './lib/facts.js'
import { buildGates } from './lib/gates.js'
import { countGates, createStore, summarize } from './lib/report.js'
import { listConfigFiles, readConfigFile, resolveFileKey } from './lib/files.js'

export const inject = ['tools']

const ROUTES = {
  report: '/api/llm-doctor.report',
  history: '/api/llm-doctor.history',
  files: '/api/llm-doctor.files',
  config: '/api/llm-doctor.config',
}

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

export function apply(ctx, config = {}) {
  const cfg = resolveConfig(config)
  const store = createStore(cfg.dataDir)
  let inFlight

  async function run({ deep = false } = {}) {
    if (inFlight) return inFlight
    inFlight = (async () => {
      const started = Date.now()
      const facts = await collectFacts(ctx, cfg, { deep })
      const gates = buildGates(facts, { deep })
      const at = new Date()
      const report = {
        id: at.toISOString().replace(/[:.]/g, '-'),
        at: at.toISOString(),
        durationMs: Date.now() - started,
        deep,
        dsh: { version: facts.dsh.version, profileDir: facts.dsh.profileDir, dataDir: cfg.dataDir },
        summary: countGates(gates),
        gates,
        facts,
      }
      report.reportPath = path.join(store.reportsDir, `${report.id}.json`)
      return store.save(report)
    })()
    try {
      return await inFlight
    } finally {
      inFlight = undefined
    }
  }

  function configFiles() {
    const latest = store.latest()
    const modelIds = latest?.facts?.route?.models?.map(m => m.id) ?? []
    return listConfigFiles({ latestPath: store.latestPath, logPath: store.logPath, modelIds })
  }

  function readConfig(key) {
    const entry = resolveFileKey(configFiles(), key)
    if (!entry) return { error: `unknown file key ${String(key ?? '')}`, keys: configFiles().map(f => f.key) }
    return readConfigFile(entry)
  }

  // ---- agent tool
  ctx.effect(() => ctx.tools.register({
    name: 'llm_doctor',
    host: 'independent',
    description:
      'Verify the DSH <-> LM Studio LLM stack gate by gate and return the verdict: DSH provider routes (baseURL, reasoning default, maxTokens, reasoningEfforts vs the server\'s accepted options), subagent limits (maxActiveSubagents vs loaded parallel slots, allowedModels, defaultModel), credential presence, recent subagent deaths by max-tokens, and the live LM Studio server (reachable, model loaded with context/TTL, tool-use support, a real tool-call probe at the route\'s effort and at effort off, a concurrency probe, per-model default parameters, JIT loading). Every gate explains why it matters and how to handle a bad value. Run it before dispatching subagents to a local model and after changing any LLM setting.',
    parameters: {
      type: 'object',
      additionalProperties: false,
      required: ['action'],
      properties: {
        action: {
          type: 'string',
          enum: ['run', 'latest', 'history', 'config'],
          description: 'run = evaluate every gate now; latest = the most recent report; history = recent runs (one line each); config = read one whitelisted config file.',
        },
        deep: {
          type: 'boolean',
          description: 'With action=run: also run the slow probes (thinking-budget honor test). Default false.',
        },
        file: {
          type: 'string',
          description: 'With action=config: dsh.profile.patch | lms.server-config | lms.model-defaults | doctor.latest | doctor.verdicts.',
        },
        id: {
          type: 'string',
          description: 'With action=history: load this run id (from the history list) as a full report instead of listing runs.',
        },
      },
    },
    isConcurrencySafe: () => true,
    timeoutMs: 180_000,
    output: {
      schema: {
        type: 'object',
        additionalProperties: false,
        required: ['ok', 'text', 'reportPath'],
        properties: {
          ok: { type: 'boolean' },
          text: { type: 'string' },
          reportPath: { type: 'string' },
        },
      },
      render: (_args, value) => [{ type: 'text', text: value.text }],
    },
    async execute(args) {
      const action = String(args?.action ?? 'run')
      if (action === 'config') {
        const file = readConfig(args?.file)
        if (file.error && !file.exists && file.keys) {
          return { ok: false, text: `${file.error}\nknown keys: ${file.keys.join(', ')}`, reportPath: store.latestPath }
        }
        return {
          ok: true,
          reportPath: file.path,
          text: `${file.path}\n${file.exists ? `${file.bytes} bytes${file.truncated ? ` (showing the first ${file.content.length})` : ''}\n${file.content}` : `missing${file.error ? `: ${file.error}` : ''}`}`,
        }
      }
      if (action === 'latest') {
        const report = store.latest()
        return { ok: true, text: summarize(report), reportPath: report?.reportPath ?? store.latestPath }
      }
      if (action === 'history') {
        if (args?.id) {
          const report = store.get(args.id)
          return { ok: Boolean(report), text: report ? summarize(report) : `no report ${args.id}`, reportPath: report?.reportPath ?? store.reportsDir }
        }
        const runs = store.list(30)
        const text = runs.length === 0
          ? 'No runs recorded yet.'
          : runs.map(r => `${r.id}${r.deep ? ' (deep)' : ''} ${r.summary.pass} pass / ${r.summary.warn} warn / ${r.summary.fail} fail / ${r.summary.skip} skip — ${Object.entries(r.summary).filter(([k, v]) => (k === 'fail' || k === 'warn') && v > 0).map(([k]) => k).join('+') || 'clean'}`).join('\n')
        return { ok: true, text, reportPath: store.logPath }
      }
      const report = await run({ deep: args?.deep === true })
      return { ok: report.summary.fail === 0, text: summarize(report), reportPath: report.reportPath }
    },
  }))

  // ---- human command
  const commands = ctx.get('commands')
  if (commands && typeof commands.register === 'function') {
    ctx.effect(() => commands.register({
      name: 'llm-doctor',
      description: 'Verify the DSH and LM Studio LLM-stack settings gate by gate and print the verdict',
      input: { hint: '[deep]' },
      handler: async invocation => {
        try {
          const report = await run({ deep: /\bdeep\b/.test(invocation.rawInput ?? '') })
          return { kind: 'success', text: summarize(report) }
        } catch (error) {
          return { kind: 'error', text: `llm-doctor failed: ${String(error?.message ?? error)}` }
        }
      },
    }))
  }

  // ---- Fetch routes for the page
  const connection = ctx.get('connection')
  if (connection?.fetch && typeof connection.fetch.register === 'function') {
    const routes = [
      {
        path: ROUTES.report,
        methods: ['GET', 'HEAD'],
        requestBody: 'buffered',
        fetch: async request => {
          const url = new URL(request.url)
          try {
            const report = url.searchParams.get('run') === '1'
              ? await run({ deep: url.searchParams.get('deep') === '1' })
              : store.latest()
            return await forMethod(request, json({ report }))
          } catch (error) {
            return await forMethod(request, json({ error: String(error?.message ?? error) }, 500))
          }
        },
      },
      {
        path: ROUTES.history,
        methods: ['GET', 'HEAD'],
        requestBody: 'buffered',
        fetch: async request => {
          const url = new URL(request.url)
          const id = url.searchParams.get('id')
          return await forMethod(request, json({ runs: store.list(60), report: id ? store.get(id) : undefined, dataDir: cfg.dataDir }))
        },
      },
      {
        path: ROUTES.files,
        methods: ['GET', 'HEAD'],
        requestBody: 'buffered',
        fetch: async request => forMethod(request, json({
          files: configFiles().map(f => ({ key: f.key, path: f.path, description: f.description })),
        })),
      },
      {
        path: ROUTES.config,
        methods: ['GET', 'HEAD'],
        requestBody: 'buffered',
        fetch: async request => {
          const key = new URL(request.url).searchParams.get('file')
          const file = readConfig(key)
          if (file.error && file.keys) return await forMethod(request, json(file, 400))
          return await forMethod(request, json({ file }))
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
