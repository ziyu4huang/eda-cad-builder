// Fact collectors for @local/llm-doctor. Every gate in lib/gates.js is a pure
// function of the object collectFacts() returns, so a stored report can be re-read
// and reasoned about without touching the host again.

import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'
import { execFile } from 'node:child_process'
import { promisify } from 'node:util'

const execFileAsync = promisify(execFile)

export const PACKAGES = {
  piAi: '@deepseek-ai/dsh-llm-pi-ai',
  subagent: '@deepseek-ai/dsh-subagent',
  modelSelection: '@deepseek-ai/dsh-tool-subagent/model-selection-settings',
  agentDefaultModel: '@deepseek-ai/dsh-agent-default-model',
}

export function dshHome() {
  return process.env.DSH_HOME || path.join(os.homedir(), '.dsh')
}

export function profileDir() {
  return process.env.DSH_PROFILE_DIR || path.join(dshHome(), 'profiles', process.env.DSH_PROFILE || 'desktop')
}

export function lmstudioHome() {
  return process.env.LMSTUDIO_HOME || path.join(os.homedir(), '.lmstudio')
}

export function dshVersion() {
  try {
    const manifest = path.join(process.env.DSH_INSTALL_DIR ?? '', 'package.json')
    return JSON.parse(fs.readFileSync(manifest, 'utf8')).version
  } catch {
    return 'unknown'
  }
}

// ---------------------------------------------------------------- DSH config

// Loader entries carry their row address under `options` ({ id, name, config }); keep plain
// { id, name } fallbacks so the self-test stubs and future shapes still resolve.
function entryName(entry) {
  return entry?.options?.name ?? entry?.name ?? entry?.moduleName ?? ''
}

function entryId(entry) {
  return entry?.options?.id ?? entry?.id ?? entry?.entryId ?? ''
}

/** The live composed config of the rows the doctor verifies, read through the config-editor seam. */
export function readDshConfig(ctx) {
  const editor = ctx.get('configEditor')
  if (!editor || typeof editor.configuration !== 'function') {
    return { available: false, entries: 0, rows: {} }
  }
  let rows
  try {
    rows = editor.configuration() || []
  } catch (error) {
    return { available: false, entries: 0, rows: {}, error: String(error?.message ?? error) }
  }
  const pick = (pkg, idHint) => {
    const byName = rows.filter(r => entryName(r?.entry) === pkg)
    const r = (idHint ? byName.find(x => entryId(x?.entry) === idHint) : undefined) ?? byName[0]
    if (!r) return undefined
    return { ...(r.inherited ?? {}), ...(r.override ?? {}), __entry: entryId(r.entry) }
  }
  return {
    available: true,
    entries: rows.length,
    rows: {
      piAi: pick(PACKAGES.piAi),
      subagent: pick(PACKAGES.subagent),
      modelSelection: pick(PACKAGES.modelSelection, 'subagent-model-selection-settings'),
      agentDefaultModel: pick(PACKAGES.agentDefaultModel),
    },
  }
}

/** Credential presence per apiKeyEnv reference; values are never read, only described. */
export async function describeCredentials(ctx, refs) {
  const out = {}
  const creds = ctx.get('credentials')
  for (const ref of [...new Set(refs.filter(Boolean))]) {
    try {
      out[ref] = creds && typeof creds.describe === 'function'
        ? await creds.describe(ref)
        : { error: 'credentials service unavailable' }
    } catch (error) {
      out[ref] = { error: String(error?.message ?? error) }
    }
  }
  return out
}

// ---------------------------------------------------------------- files

export function readJsonFile(filePath) {
  try {
    return { path: filePath, exists: true, json: JSON.parse(fs.readFileSync(filePath, 'utf8')) }
  } catch (error) {
    return { path: filePath, exists: false, error: error?.code === 'ENOENT' ? 'missing' : String(error?.message ?? error) }
  }
}

export function readServerConfig() {
  return readJsonFile(path.join(lmstudioHome(), '.internal', 'http-server-config.json'))
}

/** LM Studio keeps per-model default parameters under .internal/user-concrete-model-default-config/<publisher>/<model>.json */
export function modelDefaultsPath(modelId) {
  const [publisher, name] = String(modelId).includes('/') ? String(modelId).split('/', 2) : [String(modelId), String(modelId)]
  return path.join(lmstudioHome(), '.internal', 'user-concrete-model-default-config', publisher, `${name}.json`)
}

export function readModelDefaults(modelId) {
  const direct = readJsonFile(modelDefaultsPath(modelId))
  if (direct.exists) return direct
  const root = path.join(lmstudioHome(), '.internal', 'user-concrete-model-default-config')
  const fileName = `${String(modelId).split('/').pop()}.json`
  try {
    for (const publisher of fs.readdirSync(root)) {
      const candidate = path.join(root, publisher, fileName)
      if (fs.existsSync(candidate)) return readJsonFile(candidate)
    }
  } catch {
    // no defaults directory at all: the direct (missing) result stands
  }
  return direct
}

// ---------------------------------------------------------------- LM Studio HTTP

export async function httpJson(url, { timeoutMs = 5000, init } = {}) {
  const controller = new AbortController()
  const timer = setTimeout(() => controller.abort(), timeoutMs)
  const started = Date.now()
  try {
    const response = await fetch(url, { ...init, signal: controller.signal })
    const text = await response.text()
    let json
    try {
      json = JSON.parse(text)
    } catch {
      json = undefined
    }
    return { ok: response.ok, status: response.status, ms: Date.now() - started, json, text: text.slice(0, 2000) }
  } catch (error) {
    return { ok: false, status: 0, ms: Date.now() - started, error: error?.name === 'AbortError' ? `timeout after ${timeoutMs} ms` : String(error?.cause?.code ?? error?.message ?? error) }
  } finally {
    clearTimeout(timer)
  }
}

function baseUrlOf(base) {
  return String(base).replace(/\/+$/, '')
}

/** Three listings: /v1/models (OpenAI-compatible, ids only), /api/v1/models (native: capabilities and loaded_instances), /api/v0/models (state, loaded context). */
export async function lmsModels(baseUrl) {
  const base = baseUrlOf(baseUrl)
  const root = base.replace(/\/v1$/, '')
  const v1 = await httpJson(`${base}/models`)
  const native = await httpJson(`${root}/api/v1/models`)
  const v0 = await httpJson(`${root}/api/v0/models`)
  return {
    baseUrl: base,
    v1: { ok: v1.ok, status: v1.status, ms: v1.ms, error: v1.error, json: v1.json },
    native: { ok: native.ok, status: native.status, ms: native.ms, error: native.error, models: Array.isArray(native.json?.models) ? native.json.models : Array.isArray(native.json?.data) ? native.json.data : [] },
    v0: { ok: v0.ok, status: v0.status, ms: v0.ms, error: v0.error, models: Array.isArray(v0.json?.data) ? v0.json.data : [] },
  }
}

/** `lms ps --json`: the only source of the loaded parallel slot count and TTL. */
export async function lmsPs() {
  let lastError
  for (const bin of ['lms', path.join(lmstudioHome(), 'bin', 'lms')]) {
    try {
      const { stdout } = await execFileAsync(bin, ['ps', '--json'], { timeout: 8000 })
      const parsed = JSON.parse(stdout)
      return { ok: true, models: Array.isArray(parsed) ? parsed : [] }
    } catch (error) {
      lastError = String(error?.code ?? error?.message ?? error)
    }
  }
  return { ok: false, models: [], error: lastError }
}

const WEATHER_TOOL = {
  type: 'function',
  function: {
    name: 'get_weather',
    description: 'Get the current weather for a city',
    parameters: { type: 'object', properties: { city: { type: 'string' } }, required: ['city'] },
  },
}

export async function probeChat(baseUrl, body, timeoutMs = 20000) {
  const result = await httpJson(`${baseUrlOf(baseUrl)}/chat/completions`, {
    timeoutMs,
    init: { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify(body) },
  })
  const choice = result.json?.choices?.[0]
  const message = choice?.message ?? {}
  const toolCalls = Array.isArray(message.tool_calls)
    ? message.tool_calls.map(t => ({ name: t?.function?.name, arguments: t?.function?.arguments }))
    : []
  return {
    ok: result.ok,
    status: result.status,
    ms: result.ms,
    finish: choice?.finish_reason,
    toolCalls,
    reasoningTokens: result.json?.usage?.completion_tokens_details?.reasoning_tokens,
    completionTokens: result.json?.usage?.completion_tokens,
    content: typeof message.content === 'string' ? message.content.slice(0, 200) : undefined,
    error: result.ok ? undefined : (result.json?.error?.message ?? result.error ?? result.text?.slice(0, 200)),
  }
}

/** One tool-call round with a given reasoning effort spelling (the DSH wire value, e.g. 'high' | 'low' | 'none'). */
export function probeToolCall(baseUrl, model, effort, timeoutMs) {
  return probeChat(baseUrl, {
    model,
    max_tokens: 256,
    messages: [{ role: 'user', content: 'What is the weather in Taipei right now? Use the tool.' }],
    tools: [WEATHER_TOOL],
    tool_choice: 'auto',
    ...(effort ? { reasoning_effort: effort } : {}),
  }, timeoutMs)
}

const COUNT_PROMPT = 'List the integers from 1 to 60, one per line, nothing else.'

/** Two concurrent short requests against one baseline: a serialized server roughly doubles the concurrent times. */
export async function probeParallel(baseUrl, model, offEffort, timeoutMs) {
  const body = {
    model,
    reasoning_effort: offEffort,
    max_tokens: 200,
    messages: [{ role: 'user', content: COUNT_PROMPT }],
  }
  const single = await probeChat(baseUrl, body, timeoutMs)
  const [a, b] = await Promise.all([probeChat(baseUrl, body, timeoutMs), probeChat(baseUrl, body, timeoutMs)])
  return { singleMs: single.ms, aMs: a.ms, bMs: b.ms, ok: a.ok && b.ok, error: a.error ?? b.error }
}

const SHEEP_PROMPT = 'A farmer has 17 sheep and all but 9 run away. He buys twice as many as remain, minus half of the original flock, then sells 3. How many sheep now? Answer with just the number.'

/** Whether the server honors a thinking-token budget: a budget of 50 that still yields ~max_tokens of reasoning is ignored. */
export function probeThinkingBudget(baseUrl, model, timeoutMs) {
  return probeChat(baseUrl, {
    model,
    reasoning_effort: 'high',
    thinking_token_budget: 50,
    max_tokens: 300,
    messages: [{ role: 'user', content: SHEEP_PROMPT }],
  }, timeoutMs)
}

// ---------------------------------------------------------------- subagent death scan

/**
 * Count child sessions that ended a turn with reason max-tokens inside the window.
 * Session logs are zstd-compressed JSONL; only the recent files are decompressed, and
 * only their tail is inspected for turn/end + the subagent descriptor.
 */
export async function scanSubagentDeaths({ hours = 24, limit = 40, zstd = 'zstd' } = {}) {
  const root = path.join(dshHome(), 'sessions')
  const cutoff = Date.now() - hours * 3600_000
  const files = []
  try {
    for (const workspace of fs.readdirSync(root)) {
      const dir = path.join(root, workspace)
      if (!fs.statSync(dir).isDirectory()) continue
      for (const id of fs.readdirSync(dir)) {
        const file = path.join(dir, id, 'session.v4.jsonl.zstd')
        try {
          const stat = fs.statSync(file)
          if (stat.mtimeMs >= cutoff) files.push({ file, mtimeMs: stat.mtimeMs })
        } catch {
          // not a session directory
        }
      }
    }
  } catch {
    return { error: 'sessions directory unavailable', deaths: [], scanned: 0 }
  }
  files.sort((a, b) => b.mtimeMs - a.mtimeMs)
  const deaths = []
  let scanned = 0
  for (const { file } of files.slice(0, limit)) {
    let text
    try {
      ;({ stdout: text } = await execFileAsync(zstd, ['-d', '-c', file], { timeout: 10000, maxBuffer: 128 * 1024 * 1024 }))
    } catch (error) {
      return { error: `zstd failed: ${String(error?.code ?? error?.message ?? error)}`, deaths, scanned }
    }
    scanned += 1
    const lines = text.split('\n')
    let descriptor, selection, header, steps = 0, end, endTime
    for (const line of lines) {
      if (!line) continue
      let record
      try {
        record = JSON.parse(line)
      } catch {
        continue
      }
      if (record.type === 'subagent/descriptor') descriptor = record.data
      else if (record.type === 'model/selection') selection = record.data
      else if (record.type === 'request/header') header = record.data?.header?.config
      else if (record.type === 'assistant/message') steps += 1
      else if (record.type === 'turn/end') { end = record.data; endTime = record.time }
    }
    if (!descriptor || !end || end.reason?.kind !== 'max-tokens') continue
    deaths.push({
      file,
      endedAt: Number.isFinite(endTime) ? new Date(endTime).toISOString() : undefined,
      label: descriptor.label ?? descriptor.name,
      provider: selection?.provider,
      model: selection?.model,
      reasoningEffort: header?.reasoningEffort,
      maxTokens: header?.maxTokens,
      steps,
    })
  }
  return { deaths, scanned, windowHours: hours }
}

// ---------------------------------------------------------------- aggregate

export function resolveConfig(config = {}) {
  return {
    dataDir: typeof config.dataDir === 'string' && config.dataDir ? config.dataDir : path.join(dshHome(), 'llm-doctor'),
    lmstudioRoute: typeof config.lmstudioRoute === 'string' && config.lmstudioRoute ? config.lmstudioRoute : 'lmstudio',
    lmstudioBaseUrl: typeof config.lmstudioBaseUrl === 'string' && config.lmstudioBaseUrl ? config.lmstudioBaseUrl : undefined,
    embeddingModelId: typeof config.embeddingModelId === 'string' && config.embeddingModelId ? config.embeddingModelId : 'text-embedding-bge-m3',
    probeTimeoutMs: Number.isFinite(config.probeTimeoutMs) && config.probeTimeoutMs > 0 ? config.probeTimeoutMs : 20_000,
    deathScanHours: Number.isFinite(config.deathScanHours) && config.deathScanHours > 0 ? config.deathScanHours : 24,
  }
}

/** Everything the gates need, gathered once per run. `deep` adds the slow probes. */
export async function collectFacts(ctx, cfg, { deep = false } = {}) {
  const dsh = readDshConfig(ctx)
  const providers = dsh.rows?.piAi?.providers ?? {}
  const route = providers[cfg.lmstudioRoute]
  const models = Array.isArray(route?.models) ? route.models : []
  const credentialRefs = Object.values(providers).map(p => p?.apiKeyEnv).filter(Boolean)
  const facts = {
    embeddingModelId: cfg.embeddingModelId,
    dsh: {
      ...dsh,
      version: dshVersion(),
      home: dshHome(),
      profileDir: profileDir(),
      patchPath: path.join(profileDir(), 'cordis.patch.yml'),
      credentials: await describeCredentials(ctx, credentialRefs),
    },
    route: route ? { key: cfg.lmstudioRoute, ...route, models } : undefined,
    lms: { reachable: false, models: undefined, ps: undefined, serverConfig: readServerConfig(), modelDefaults: {}, probes: {} },
    deaths: undefined,
  }
  const baseUrl = cfg.lmstudioBaseUrl ?? route?.baseURL
  facts.deaths = await scanSubagentDeaths({ hours: cfg.deathScanHours })
  if (!baseUrl) return facts
  facts.lms.baseUrl = baseUrl
  facts.lms.models = await lmsModels(baseUrl)
  facts.lms.reachable = facts.lms.models.v0.ok || facts.lms.models.native.ok || facts.lms.models.v1.ok
  const v1DefaultEffort = id => facts.lms.models.native.models.find(m => `${m.publisher ?? ''}/${m.key ?? ''}` === id || m.key === id || m.id === id)?.capabilities?.reasoning?.default
  if (facts.lms.reachable) {
    facts.lms.ps = await lmsPs()
    for (const model of models) facts.lms.modelDefaults[model.id] = readModelDefaults(model.id)
    const primary = models[0]?.id
    const offEffort = models[0]?.reasoningEfforts?.off ?? 'none'
    // The route default names a DSH *level*; the wire value comes from the model's reasoningEfforts map
    // (level `off` → wire `none`). Sending the level itself gets HTTP 400 (observed 2026-12-26 after D11).
    const level = route.reasoning ?? v1DefaultEffort(models[0]?.id)
    const defaultEffort = models[0]?.reasoningEfforts?.[level] || (level === 'off' ? 'none' : level)
    if (primary) {
      facts.lms.probes.toolCall = await probeToolCall(baseUrl, primary, defaultEffort, cfg.probeTimeoutMs)
      facts.lms.probes.toolCallOff = await probeToolCall(baseUrl, primary, offEffort, cfg.probeTimeoutMs)
      facts.lms.probes.parallel = await probeParallel(baseUrl, primary, offEffort, cfg.probeTimeoutMs)
      if (deep) facts.lms.probes.thinkingBudget = await probeThinkingBudget(baseUrl, primary, cfg.probeTimeoutMs)
    }
  }
  return facts
}
