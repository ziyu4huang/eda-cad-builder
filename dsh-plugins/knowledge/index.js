// @local/dsh-knowledge — Host half: a cross-project pitfall store that agents consult,
// that consults the agent (a prompt digest of the pitfalls for this workspace), and that
// appends an advisory to a tool result when a call matches a known pitfall pattern.
//
//   dsh_knowledge tool   search | get | add | check | list | stats
//   /knowledge [query]   the same search as a human command
//   system prompt        a short digest of the newest pitfalls that apply to this workspace
//   tools/post-execute   advisory text appended to bash results whose command matches a
//                        record's detect pattern (never blocks)
//   /api/dsh-knowledge.* authenticated Fetch routes the sidebar page reads

import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath } from 'node:url'
import { createStore, defaultStorePath, formatRecord, SCOPES } from './lib/store.js'

export const inject = ['tools']

const HERE = path.dirname(fileURLToPath(import.meta.url))

export function resolveConfig(config = {}) {
  const num = (v, d) => (Number.isFinite(v) && v >= 0 ? v : d)
  return {
    storePath: typeof config.storePath === 'string' && config.storePath ? config.storePath : defaultStorePath(),
    seed: config.seed !== false,
    digestMax: num(config.digestMax, 8),
    advisory: config.advisory !== false,
    loopBreaker: {
      enabled: config.loopBreaker?.enabled !== false,
      maxRepeats: Number.isFinite(config.loopBreaker?.maxRepeats) && config.loopBreaker.maxRepeats >= 2 ? config.loopBreaker.maxRepeats : 8,
      exempt: Array.isArray(config.loopBreaker?.exempt) ? config.loopBreaker.exempt.map(String) : ['job_output', 'job_list', 'wait_agent'],
    },
    searchLimit: num(config.searchLimit, 8),
  }
}

function json(value, status = 200) {
  return new Response(JSON.stringify(value), {
    status,
    headers: { 'content-type': 'application/json; charset=utf-8', 'cache-control': 'no-store' },
  })
}

async function forMethod(request, response) {
  if (request.method === 'GET') return response
  await response.body?.cancel()
  return new Response(null, { status: response.status, headers: response.headers })
}

function projectOf(cwd) {
  if (!cwd) return undefined
  return path.basename(String(cwd).replace(/\/+$/, '')) || undefined
}

export function apply(ctx, config = {}) {
  const cfg = resolveConfig(config)
  const store = createStore(cfg.storePath)

  if (store.load().length === 0 && cfg.seed) {
    try {
      for (const record of JSON.parse(fs.readFileSync(path.join(HERE, 'lib', 'seed.json'), 'utf8'))) {
        try {
          store.add(record)
        } catch {
          // one bad seed record must not stop the others
        }
      }
    } catch {
      // no seed file: the store simply starts empty
    }
  }

  function searchAll(query, options = {}) {
    return store.search(query, { limit: cfg.searchLimit, ...options })
  }

  // ---- agent tool
  ctx.effect(() => ctx.tools.register({
    name: 'dsh_knowledge',
    host: 'independent',
    description:
      'The pitfall knowledge base shared by every DSH workspace: records of what went wrong (symptom), why (root cause) and what to do instead (fix), each with evidence pointers and optional detect patterns. Consult it before changing DSH/LM Studio/model settings, writing shell one-liners on macOS, editing a ledger, or dispatching subagents; add a record whenever you diagnose a new pitfall so it is never stepped on again. A short digest of this workspace\'s pitfalls is already in your system prompt; search when you need the full record.',
    parameters: {
      type: 'object',
      additionalProperties: false,
      required: ['action'],
      properties: {
        action: {
          type: 'string',
          enum: ['search', 'get', 'add', 'check', 'list', 'stats'],
          description: 'search = ranked keyword matches for a query; get = one record by id; add = store a new record; check = test a shell command (or other text) against every detect pattern; list = newest records, optionally one scope; stats = counts and the store path.',
        },
        query: { type: 'string', description: 'search: keywords (title/tags/symptom/fix are weighted).' },
        id: { type: 'string', description: 'get: record id such as K0007.' },
        scope: { type: 'string', enum: SCOPES, description: 'search/list: limit to one scope.' },
        limit: { type: 'integer', description: 'search/list: maximum records (default 8, max 50).' },
        command: { type: 'string', description: 'check: the shell command or text to test against detect patterns.' },
        title: { type: 'string', description: 'add: one-line name of the pitfall.' },
        symptom: { type: 'string', description: 'add: what was observed.' },
        rootCause: { type: 'string', description: 'add: why it happened.' },
        fix: { type: 'string', description: 'add: what to do instead.' },
        project: { type: 'string', description: 'add: workspace this applies to (directory basename); omit for every workspace.' },
        tags: { type: 'array', items: { type: 'string' }, description: 'add: keywords.' },
        evidence: { type: 'array', items: { type: 'string' }, description: 'add: pointers (file paths, doc sections, report files).' },
        detectPattern: { type: 'string', description: 'add: optional case-insensitive regex; when a bash command matches it, the advice is appended to that tool result.' },
        detectAdvice: { type: 'string', description: 'add: one-line reminder shown when detectPattern matches.' },
      },
    },
    isConcurrencySafe: () => true,
    timeoutMs: 30_000,
    output: {
      schema: {
        type: 'object',
        additionalProperties: false,
        required: ['ok', 'text', 'storePath'],
        properties: { ok: { type: 'boolean' }, text: { type: 'string' }, storePath: { type: 'string' } },
      },
      render: (_args, value) => [{ type: 'text', text: value.text }],
    },
    async execute(args) {
      const action = String(args?.action ?? 'search')
      const done = (ok, text) => ({ ok, text, storePath: store.filePath })
      const limit = Math.min(50, Math.max(1, Number.isFinite(args?.limit) ? args.limit : cfg.searchLimit))
      try {
        if (action === 'get') {
          const rec = store.get(args?.id)
          return done(Boolean(rec), rec ? formatRecord(rec) : `no record ${args?.id}`)
        }
        if (action === 'add') {
          if (!args.scope) args.scope = undefined
          const { record, created } = store.add({
            scope: args.scope, project: args.project, title: args.title, symptom: args.symptom, rootCause: args.rootCause, fix: args.fix,
            tags: args.tags, evidence: args.evidence,
            detect: args.detectPattern ? { tool: 'bash', pattern: args.detectPattern, advice: args.detectAdvice ?? '' } : undefined,
          })
          return done(true, `${created ? 'added' : 'already present'} ${record.id}: ${record.title}`)
        }
        if (action === 'check') {
          const hits = store.detect('bash', args?.command ?? '')
          return done(true, hits.length === 0 ? 'no detect pattern matched' : hits.map(h => `${h.record.id} ${h.record.title}\n  → ${h.advice || h.record.fix}`).join('\n'))
        }
        if (action === 'list') {
          const recs = store.forProject(undefined, limit).filter(r => !args?.scope || r.scope === args.scope)
          return done(true, recs.length === 0 ? 'no records' : recs.map(r => formatRecord(r, { brief: true })).join('\n'))
        }
        if (action === 'stats') {
          const s = store.stats()
          return done(true, `${s.total} records (${Object.entries(s.byScope).map(([k, v]) => `${k} ${v}`).join(', ')}); ${s.withDetect} with detect patterns; store ${s.path}`)
        }
        const query = String(args?.query ?? '')
        if (!query.trim()) return done(false, 'search needs a query')
        const hits = searchAll(query, { scope: args?.scope, limit })
        return done(hits.length > 0, hits.length === 0 ? `no record matches "${query}"` : hits.map(h => formatRecord(h, { brief: true })).join('\n'))
      } catch (error) {
        return done(false, `dsh_knowledge ${action} failed: ${String(error?.message ?? error)}`)
      }
    },
  }))

  // ---- human command
  const commands = ctx.get('commands')
  if (commands && typeof commands.register === 'function') {
    ctx.effect(() => commands.register({
      name: 'knowledge',
      description: 'Search the pitfall knowledge base (no argument: counts and store path)',
      input: { hint: '<query>' },
      handler: invocation => {
        const query = (invocation.rawInput ?? '').trim()
        if (!query) {
          const s = store.stats()
          return { kind: 'success', text: `Knowledge base: ${s.total} records (${Object.entries(s.byScope).map(([k, v]) => `${k} ${v}`).join(', ')}), ${s.withDetect} with detect patterns — ${s.path}` }
        }
        const hits = searchAll(query)
        return { kind: 'success', text: hits.length === 0 ? `No record matches "${query}".` : hits.map(h => formatRecord(h, { brief: true })).join('\n') }
      },
    }))
  }

  // ---- advisory: append a reminder to bash results that match a known pitfall
  if (cfg.advisory) {
    ctx.on('tools/post-execute', async (exec, result, next) => {
      try {
        if (exec?.name !== 'bash' || !result || result.isError !== false || !Array.isArray(result.content)) return next()
        const command = String(exec.arguments?.command ?? '')
        const hits = store.detect('bash', command).slice(0, 3)
        if (hits.length === 0) return next()
        const notes = hits.map(h => `[knowledge ${h.record.id}] ${h.advice || h.record.fix}`).join('\n')
        return { kind: 'accept', content: [...result.content, { type: 'text', text: `\n⚠ known pitfall:\n${notes}` }] }
      } catch {
        return next()
      }
    })
  }

  // ---- loop breaker: deny a tool call that repeats the previous call verbatim N times in a row
  // (2026-12-26 K0016: a qwen4 worker ran the identical `cat` 190 times; the advisory reminder
  // plugin did not stop it). Polling tools are exempt because identical polling is legitimate.
  if (cfg.loopBreaker.enabled) {
    const last = new Map()
    ctx.effect(() => ctx.tools.guard(exec => {
      const tool = String(exec?.name ?? '')
      if (cfg.loopBreaker.exempt.includes(tool)) return undefined
      const key = String(exec.agent?.id ?? 'root')
      let sig
      try {
        sig = `${tool}:${JSON.stringify(exec.arguments ?? {})}`
      } catch {
        return undefined
      }
      const state = last.get(key)
      if (state && state.sig === sig) state.count += 1
      else last.set(key, { sig, count: 1 })
      if ((last.get(key)?.count ?? 0) <= cfg.loopBreaker.maxRepeats) return undefined
      return `loop breaker: this exact ${tool || 'tool'} call has now been made ${last.get(key).count} times in a row with identical arguments and is being refused. Do something different - change the arguments, use another tool, or write the DONE file and end your turn.`
    }))
  }

  // ---- prompt digest: the newest pitfalls that apply to this workspace
  const systemPrompt = ctx.get('systemPrompt')
  if (systemPrompt && typeof systemPrompt.section === 'function' && cfg.digestMax > 0) {
    let order = 610
    try {
      order = systemPrompt.getSectionOrder('TEAM_POLICY') + 10
    } catch {
      // the canonical name moved: the fallback keeps the digest after the policy sections
    }
    ctx.effect(() => systemPrompt.section({
      name: 'dsh-knowledge',
      order,
      text: context => {
        const project = projectOf(context?.session?.header?.cwd)
        const recs = store.forProject(project, cfg.digestMax)
        if (recs.length === 0) return ''
        const lines = ['Known pitfalls for this workspace (full records: dsh_knowledge action=get):']
        for (const r of recs) lines.push(`- [${r.id}] ${r.title} → ${r.fix}`)
        return lines.join('\n')
      },
    }))
  }

  // ---- Fetch routes for the page
  const connection = ctx.get('connection')
  if (connection?.fetch && typeof connection.fetch.register === 'function') {
    const routes = [
      {
        path: '/api/dsh-knowledge.list',
        methods: ['GET', 'HEAD'],
        requestBody: 'buffered',
        fetch: async request => {
          const url = new URL(request.url)
          const q = url.searchParams.get('q') ?? ''
          const scope = url.searchParams.get('scope') ?? undefined
          const project = url.searchParams.get('project') ?? undefined
          const records = q.trim() || scope || project
            ? store.search(q, { scope, project, limit: 50 })
            : store.forProject(undefined, 50)
          return await forMethod(request, json({ records, stats: store.stats(), scopes: SCOPES }))
        },
      },
      {
        path: '/api/dsh-knowledge.get',
        methods: ['GET', 'HEAD'],
        requestBody: 'buffered',
        fetch: async request => {
          const record = store.get(new URL(request.url).searchParams.get('id'))
          return await forMethod(request, record ? json({ record }) : json({ error: 'unknown id' }, 404))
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
