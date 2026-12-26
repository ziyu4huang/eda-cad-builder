// Gate definitions for @local/llm-doctor. Each gate is a pure function of the facts
// object (lib/facts.js) and returns one record:
//   { id, area, title, status, observed, expected, why, hint, evidence, file, deep, ms }
// status: pass | warn | fail | skip | info. `file` names a whitelisted config-file key
// the page can open next to the gate (lib/files.js in index.js owns the whitelist).

import { PACKAGES } from './facts.js'

export const FILE = {
  patch: 'dsh.profile.patch',
  server: 'lms.server-config',
  defaults: 'lms.model-defaults',
  latest: 'doctor.latest',
  verdicts: 'doctor.verdicts',
}

const SPIRAL_EVIDENCE = 'Observed 2026-12-26 with qwen4-35b-a3b (4-bit mlx): a reasoning block of 64,768 tokens (2m16s) at effort high, 24,576 at effort low, and a 102 KB verbatim repetition loop in the text channel at effort off — every one ended the turn with max-tokens and the subagent "ran out of room" with its work lost.'

function gate(id, area, title, status, fields = {}) {
  return {
    id,
    area,
    title,
    status,
    observed: String(fields.observed ?? ''),
    expected: String(fields.expected ?? ''),
    why: String(fields.why ?? ''),
    hint: String(fields.hint ?? ''),
    evidence: fields.evidence,
    file: fields.file,
    deep: fields.deep === true,
    ms: fields.ms,
  }
}

const skip = (id, area, title, reason) => gate(id, area, title, 'skip', { observed: reason })

function effectiveMaxTokens(f, model) {
  return model.maxTokens ?? f.route?.defaultMaxTokens ?? 128_000
}

/** LM Studio spells "off" where DSH's openai-completions wire form says "none"; both are accepted. */
function normalizeEffort(value) {
  const v = String(value ?? '').toLowerCase()
  return v === 'none' ? 'off' : v
}

/** The native /api/v1/models entry (capabilities + loaded_instances) for one model id. */
function v1Model(f, id) {
  const models = f.lms?.models?.native?.models ?? []
  return models.find(m => `${m.publisher ?? ''}/${m.key ?? ''}` === id || m.id === id || m.key === id)
}

function loadedInstance(f, id) {
  return v1Model(f, id)?.loaded_instances?.[0]
}

// ------------------------------------------------------------------ DSH gates

function gConfigSource(f) {
  const id = 'dsh.config.source'
  if (!f.dsh.available) {
    return gate(id, 'dsh', 'DSH composed configuration is readable', 'warn', {
      observed: f.dsh.error ?? 'config-editor seam not available',
      expected: 'the live composed rows of this profile',
      why: 'Every DSH gate reads the composed configuration the Loader actually runs with (profile patch over bundle layers), never the YAML on disk; without it the DSH gates below are skipped.',
      hint: 'Run the doctor inside the DSH Host (the sidebar page, the llm_doctor tool or /llm-doctor); the config-editor seam ships with the Web composition.',
    })
  }
  const missing = Object.entries(f.dsh.rows).filter(([, v]) => v === undefined).map(([k]) => PACKAGES[k] ?? k)
  return gate(id, 'dsh', 'DSH composed configuration is readable', missing.length ? 'warn' : 'pass', {
    observed: `${f.dsh.entries} rows composed; missing: ${missing.length ? missing.join(', ') : 'none'}`,
    expected: `rows for ${Object.values(PACKAGES).join(', ')}`,
    why: 'The doctor verifies what DSH will really send: provider routes, the subagent cap and the model-selection allowlist are read from the live composition, so a GUI edit that has not reached the Loader shows up as a stale value.',
    hint: missing.length ? `These rows are not mounted in this profile, so their gates are skipped: ${missing.join(', ')}.` : '',
    evidence: { version: f.dsh.version, profileDir: f.dsh.profileDir, patchPath: f.dsh.patchPath },
    file: FILE.patch,
  })
}

function gRoute(f, cfg) {
  const id = 'dsh.lmstudio.route'
  const title = `pi-ai provider route "${cfg.lmstudioRoute}" is declared`
  const why = 'A subagent dispatched with provider "lmstudio" resolves through this route; a missing route or an empty models list fails the dispatch before any request reaches LM Studio (UNKNOWN_MODEL).'
  if (!f.dsh.available) return skip(id, 'dsh', title, 'DSH composed configuration not readable')
  const r = f.route
  if (!r) {
    return gate(id, 'dsh', title, 'fail', {
      observed: 'route not declared', expected: `providers.${cfg.lmstudioRoute} with baseURL and models`,
      why, hint: `Add a ${cfg.lmstudioRoute} route under @deepseek-ai/dsh-llm-pi-ai providers: api: openai-completions, baseURL: http://127.0.0.1:1234/v1, and a models list.`, file: FILE.patch,
    })
  }
  const status = !r.baseURL || r.models.length === 0 ? 'fail' : 'pass'
  return gate(id, 'dsh', title, status, {
    observed: `baseURL ${r.baseURL ?? 'MISSING'}; api ${r.api ?? 'catalog default'}; models ${r.models.map(m => m.id).join(', ') || 'NONE'}`,
    expected: 'a baseURL on the LM Studio OpenAI endpoint and at least one model entry',
    why, hint: status === 'fail' ? 'Declare baseURL (…/v1) and at least one model under the route.' : '',
    evidence: { compat: r.compat, defaultContextWindow: r.defaultContextWindow, defaultMaxTokens: r.defaultMaxTokens, streamIdleTimeoutMs: r.streamIdleTimeoutMs },
    file: FILE.patch,
  })
}

function gMaxTokens(f) {
  const id = 'dsh.lmstudio.max_tokens'
  const title = 'Per-model maxTokens bounds a runaway step without truncating real writes'
  const why = `maxTokens is the only output cap DSH can put on a model step, and reasoning tokens count toward it. When a thinking model spirals, or a no-think model falls into a verbatim repetition loop, the whole cap is spent in one step; the turn then ends with max-tokens and the subagent "runs out of room" with its work lost. ${SPIRAL_EVIDENCE}`
  if (!f.route || f.route.models.length === 0) return skip(id, 'dsh', title, 'no lmstudio route models')
  const rows = f.route.models.map(m => ({ id: m.id, maxTokens: effectiveMaxTokens(f, m), contextWindow: m.contextWindow ?? f.route.defaultContextWindow }))
  const tooHigh = rows.filter(r => r.maxTokens > 32_768)
  const tooLow = rows.filter(r => r.maxTokens < 8192)
  const status = tooHigh.length || tooLow.length ? 'warn' : 'pass'
  return gate(id, 'dsh', title, status, {
    observed: rows.map(r => `${r.id}: ${r.maxTokens}`).join('; '),
    expected: '8192–32768 per model (a runaway then costs ≤ ~70 s; a 1,500-line file write ≈ 12K tokens still fits)',
    why,
    hint: tooHigh.length
      ? `Lower maxTokens for ${tooHigh.map(r => r.id).join(', ')} to 16384–24576: a spiral costs seconds instead of minutes and the lost work is bounded.`
      : tooLow.length
        ? `Raise maxTokens for ${tooLow.map(r => r.id).join(', ')} to ≥ 8192 so one large write is not cut off.`
        : '',
    evidence: rows,
    file: FILE.patch,
  })
}

function gEfforts(f) {
  const id = 'dsh.lmstudio.reasoning_efforts'
  const title = 'Every DSH reasoningEfforts spelling is accepted by LM Studio'
  const why = 'reasoningEfforts maps each DSH level to the wire value sent as reasoning_effort. LM Studio only accepts the options the loaded runtime advertises (capabilities.reasoning.allowed_options); a level the server rejects fails the request, and a missing level hides it from every effort selector.'
  if (!f.route || f.route.models.length === 0) return skip(id, 'dsh', title, 'no lmstudio route models')
  if (!f.lms.reachable) return skip(id, 'dsh', title, 'LM Studio not reachable')
  const rows = []
  for (const m of f.route.models) {
    const allowed = (v1Model(f, m.id)?.capabilities?.reasoning?.allowed_options ?? []).map(normalizeEffort)
    const declared = Object.entries(m.reasoningEfforts ?? {}).map(([level, wire]) => ({ level, wire: normalizeEffort(wire || level) }))
    rows.push({ id: m.id, allowed, declared, rejected: declared.filter(d => !allowed.includes(d.wire)) })
  }
  const rejected = rows.flatMap(r => r.rejected.map(d => `${r.id}:${d.level}→${d.wire}`))
  return gate(id, 'dsh', title, rejected.length ? 'fail' : 'pass', {
    observed: rejected.length ? `rejected: ${rejected.join(', ')}` : rows.map(r => `${r.id}: [${r.declared.map(d => d.wire).join(', ')}] ⊆ [${r.allowed.join(', ')}]`).join('; '),
    expected: 'each declared wire value ∈ the server\'s allowed_options',
    why, hint: rejected.length ? `Remove or re-spell the rejected levels in the model's reasoningEfforts (the server advertises: ${rows.map(r => `${r.id} [${r.allowed.join(', ')}]`).join('; ')}).` : '',
    evidence: rows,
    file: FILE.patch,
  })
}

function gDefaultReasoning(f) {
  const id = 'dsh.lmstudio.default_reasoning'
  const title = 'Default reasoning effort of the route vs. what workers should get'
  const why = 'A child dispatched without reasoning_effort inherits the route default (the profile\'s `reasoning` field, else the model\'s own default). With thinking on, a local model that cannot resolve an ambiguous step deliberates in the reasoning channel until maxTokens — 2 of 2 a2 workers died this way at effort low. With effort off it acts immediately (36 steps in 80 s) but may still loop in the text channel on hopeless tasks, so off is necessary, not sufficient.'
  if (!f.route) return skip(id, 'dsh', title, 'no lmstudio route')
  const routeDefault = f.route.reasoning
  const serverDefault = v1Model(f, f.route.models[0]?.id)?.capabilities?.reasoning?.default
  const effective = routeDefault ?? serverDefault ?? 'high'
  const status = effective === 'off' || effective === 'none' ? 'pass' : effective === 'low' ? 'warn' : 'warn'
  return gate(id, 'dsh', title, status, {
    observed: `route default ${routeDefault ?? '(unset)'}; server default ${serverDefault ?? '(unknown)'}; effective ${effective}`,
    expected: 'off for worker dispatches (pass reasoning_effort: off explicitly, or set the route default to off)',
    why,
    hint: 'Pass reasoning_effort "off" in every sdl_dispatch/subagent call to this route, or set `reasoning: off` on the provider route when the route only serves workers.',
    evidence: { routeDefault, serverDefault, modelDefaultReasoning: f.route.models.map(m => ({ id: m.id, reasoning: m.reasoning ?? null })) },
    file: FILE.patch,
  })
}

function gDefaultModel(f) {
  const id = 'dsh.subagent.default_model'
  const title = 'Subagent defaultModel names a resolvable route'
  const why = 'Route-less subagents (every dispatch that names no provider/model) run on defaultModel; if that route is not served, the dispatch fails at creation.'
  const ms = f.dsh.rows?.modelSelection
  if (!f.dsh.available || !ms) return skip(id, 'dsh', title, 'model-selection-settings row not mounted')
  const dm = ms.defaultModel
  if (!dm?.provider) return gate(id, 'dsh', title, 'fail', { observed: 'no defaultModel', expected: 'provider + model', why, hint: 'Set subagent-model-selection-settings.defaultModel (or disable the allowlist).', file: FILE.patch })
  const inPiAi = Boolean(f.dsh.rows?.piAi?.providers?.[dm.provider])
  const ownRoutes = (f.dsh.rows?.piAi?.providers ?? {})[dm.provider]?.models?.some(m => m.id === dm.model) ?? false
  const status = inPiAi || !f.dsh.rows?.piAi ? 'pass' : 'info'
  return gate(id, 'dsh', title, status, {
    observed: `${dm.provider}/${dm.model} (${inPiAi ? (ownRoutes ? 'pi-ai route, model listed' : 'pi-ai route, model from the installed catalog') : 'route served by another provider plugin; not checked here'})`,
    expected: 'a route the LLM seam serves', why,
    hint: status === 'info' ? 'Routes such as zai-coding-plan come from other plugins; verify them with a one-off dispatch.' : '',
    evidence: { defaultModel: dm, agentDefaultModel: f.dsh.rows?.agentDefaultModel ? { provider: f.dsh.rows.agentDefaultModel.provider, model: f.dsh.rows.agentDefaultModel.model } : undefined },
    file: FILE.patch,
  })
}

function gAllowedModels(f) {
  const id = 'dsh.subagent.allowed_models'
  const title = 'Subagent allowlist entries name existing routes and models'
  const why = 'With the selection allowlist enabled, a child may only be dispatched on an allowed model. An entry whose route or model does not exist is silently unusable, and when the allowlist hides the strong model the orchestrators cannot escalate hard tasks to it.'
  const ms = f.dsh.rows?.modelSelection
  if (!f.dsh.available || !ms) return skip(id, 'dsh', title, 'model-selection-settings row not mounted')
  if (ms.enabled === false) return gate(id, 'dsh', title, 'info', { observed: 'allowlist disabled: every served model is selectable', expected: '—', why, hint: 'Enable it to pin workers to the local route.', file: FILE.patch })
  const allowed = Array.isArray(ms.allowedModels) ? ms.allowedModels : []
  const providers = f.dsh.rows?.piAi?.providers ?? {}
  const rows = allowed.map(a => {
    const route = providers[a.provider]
    return {
      entry: `${a.provider}/${a.model}`,
      route: route ? 'pi-ai' : 'other-plugin',
      modelListed: route ? (route.models ?? []).some(m => m.id === a.model) : null,
    }
  })
  const bad = rows.filter(r => r.route === 'pi-ai' && r.modelListed === false)
  return gate(id, 'dsh', title, bad.length ? 'fail' : 'pass', {
    observed: rows.map(r => `${r.entry} (${r.route}${r.modelListed === false ? ', model NOT in route' : r.modelListed ? ', listed' : ''})`).join('; ') || 'allowlist empty',
    expected: 'every allowed entry resolvable; the strong cloud model present for escalation',
    why, hint: bad.length ? `Fix or remove: ${bad.map(r => r.entry).join(', ')}.` : (rows.some(r => /glm-5\.4|claude|gpt/.test(r.entry)) ? '' : 'Consider adding the strong cloud model (e.g. zai-coding-plan/glm-5.4) so hard tasks can leave the local route.'),
    evidence: rows,
    file: FILE.patch,
  })
}

function gMaxActive(f) {
  const id = 'dsh.subagent.max_active'
  const title = 'maxActiveSubagents fits the loaded parallel slots of the local model'
  const why = 'LM Studio serves `parallel` concurrent sequences per loaded model. More concurrent subagents than slots queue behind each other (each step waits for the other\'s stream to finish), and an OpenViking extraction or the orchestrator\'s own call competes for the same slots.'
  const sub = f.dsh.rows?.subagent
  if (!f.dsh.available || !sub) return skip(id, 'dsh', title, 'dsh-subagent row not mounted')
  const maxActive = sub.maxActiveSubagents ?? 1
  const primary = f.route?.models?.[0]?.id
  const inst = primary ? loadedInstance(f, primary) : undefined
  const fromPs = primary ? f.lms.ps?.models?.find(m => m.identifier === primary || m.modelKey === primary) : undefined
  const parallelValue = inst?.config?.parallel ?? fromPs?.parallel
  if (parallelValue === undefined) return skip(id, 'dsh', title, primary ? `model ${primary} not loaded; parallel unknown` : 'no local model')
  const status = parallelValue < maxActive ? 'warn' : 'pass'
  return gate(id, 'dsh', title, status, {
    observed: `maxActiveSubagents ${maxActive}; ${primary} parallel ${parallelValue}`,
    expected: 'parallel ≥ maxActiveSubagents',
    why,
    hint: status === 'warn' ? `Reload the model with --parallel ${maxActive} (lms load <model> -c <ctx> --parallel ${maxActive} --ttl 86400) or lower maxActiveSubagents to ${parallelValue}.` : '',
    evidence: { maxActiveSubagents: maxActive, parallel: parallelValue, contextLength: inst?.config?.context_length, remainingTtlSeconds: inst?.remaining_ttl_seconds },
    file: FILE.patch,
  })
}

function gCredentials(f) {
  const id = 'dsh.credentials'
  const title = 'Every provider apiKeyEnv reference resolves to a configured credential'
  const why = 'A route whose apiKeyEnv reference resolves to nothing fails each request with MISSING_CREDENTIAL; an empty stored value counts as absent. LM Studio needs any non-empty placeholder, cloud routes need the real key.'
  const entries = Object.entries(f.dsh.credentials ?? {})
  if (entries.length === 0) return gate(id, 'dsh', title, 'info', { observed: 'no apiKeyEnv references on pi-ai routes', expected: '—', why, hint: '' })
  const missing = entries.filter(([, info]) => !(info && info.configured === true))
  return gate(id, 'dsh', title, missing.length ? 'fail' : 'pass', {
    observed: entries.map(([ref, info]) => `${ref}: ${info?.configured === true ? `configured (${info.source ?? 'store'})` : info?.error ?? 'NOT configured'}`).join('; '),
    expected: 'configured: true for every reference', why,
    hint: missing.length ? `Set ${missing.map(([ref]) => ref).join(', ')} in the credentials store (Models settings → provider key) — any non-empty value for LM Studio.` : '',
    evidence: Object.fromEntries(entries.map(([ref, info]) => [ref, { configured: info?.configured, source: info?.source, error: info?.error }])),
  })
}

function gDeaths(f) {
  const id = 'dsh.subagent.deaths'
  const title = `No subagent died of max-tokens in the last ${f.deaths?.windowHours ?? 24} h`
  const why = 'A child whose turn ends with reason max-tokens "ran out of room": the model spent the whole output cap on one step (a reasoning spiral or a verbatim text loop) and never reached a tool call. Each such death loses the child\'s whole run; two in a row on the same task means the model cannot crack that task in this configuration.'
  if (!f.deaths || f.deaths.error) return skip(id, 'dsh', title, f.deaths?.error ?? 'session scan unavailable')
  const deaths = f.deaths.deaths
  const byModel = {}
  for (const d of deaths) {
    const key = `${d.provider ?? '?'}/${d.model ?? '?'}@${d.reasoningEffort ?? 'default'}`
    byModel[key] = (byModel[key] ?? 0) + 1
  }
  return gate(id, 'dsh', title, deaths.length ? 'warn' : 'pass', {
    observed: `${deaths.length} max-tokens death(s) in ${f.deaths.scanned} recent session(s)${deaths.length ? `: ${Object.entries(byModel).map(([k, n]) => `${k} ×${n}`).join(', ')}` : ''}`,
    expected: '0',
    why,
    hint: deaths.length
      ? `For ${Object.keys(byModel).join(', ')}: dispatch with reasoning_effort off and a bounded maxTokens (see dsh.lmstudio.max_tokens); if a task still dies twice, route that task to a stronger model instead of retrying.`
      : '',
    evidence: deaths.map(d => ({ endedAt: d.endedAt, label: d.label, model: `${d.provider ?? '?'}/${d.model ?? '?'}`, reasoningEffort: d.reasoningEffort, maxTokens: d.maxTokens, steps: d.steps })),
  })
}

// ------------------------------------------------------------------ LM Studio gates

function gReachable(f) {
  const id = 'lms.reachable'
  const title = 'LM Studio server is reachable'
  if (!f.lms.baseUrl) return skip(id, 'lms', title, 'no baseURL to probe')
  const v0 = f.lms.models?.v0
  if (f.lms.reachable) {
    return gate(id, 'lms', title, 'pass', {
      observed: `${f.lms.baseUrl} answered /api/v0/models in ${v0?.ms ?? '?'} ms`,
      expected: 'HTTP 200 from the OpenAI-compatible endpoint', why: 'Every subagent request on the local route goes to this server; when it is down the dispatch fails at the first step with a transport error.',
      evidence: { v0Status: v0?.status, v1Status: f.lms.models?.v1?.status },
    })
  }
  return gate(id, 'lms', title, 'fail', {
    observed: `${f.lms.baseUrl}: ${v0?.error ?? `HTTP ${v0?.status}`}`,
    expected: 'HTTP 200 from the OpenAI-compatible endpoint',
    why: 'Every subagent request on the local route goes to this server; when it is down the dispatch fails at the first step with a transport error.',
    hint: 'Start the server (LM Studio → Developer → Start server, or `lms server start`), and check that the route baseURL matches the port.',
  })
}

function gLoaded(f) {
  const id = 'lms.model_loaded'
  const title = 'The route\'s model is loaded with enough context'
  const why = 'A request for an unloaded model is JIT-loaded only when justInTimeModelLoading is on — and a JIT load can evict the previously loaded model (OpenViking\'s embedder), breaking extraction. When the loaded context is smaller than the DSH contextWindow, requests beyond it fail mid-run.'
  if (!f.lms.reachable || !f.route?.models?.length) return skip(id, 'lms', title, 'server not reachable or no route models')
  const rows = f.route.models.map(m => {
    const inst = loadedInstance(f, m.id)
    const state = f.lms.models.v0.models.find(x => x.id === m.id)?.state ?? v1Model(f, m.id)?.state
    return { id: m.id, state: inst ? 'loaded' : (state ?? 'unknown'), loadedContext: inst?.config?.context_length, dshContextWindow: m.contextWindow ?? f.route.defaultContextWindow, remainingTtlSeconds: inst?.remaining_ttl_seconds }
  })
  const unloaded = rows.filter(r => r.state !== 'loaded')
  const short = rows.filter(r => r.state === 'loaded' && r.loadedContext && r.dshContextWindow && r.loadedContext < r.dshContextWindow)
  const status = unloaded.length ? (unloaded.length === rows.length ? 'fail' : 'warn') : short.length ? 'warn' : 'pass'
  return gate(id, 'lms', title, status, {
    observed: rows.map(r => `${r.id}: ${r.state}${r.loadedContext ? ` (ctx ${r.loadedContext}${typeof r.remainingTtlSeconds === 'number' && r.remainingTtlSeconds > 0 ? `, ttl ${Math.round(r.remainingTtlSeconds / 3600)} h` : ''})` : ''}`).join('; '),
    expected: 'loaded; loaded context ≥ the DSH contextWindow you will actually use',
    why,
    hint: unloaded.length
      ? `Load explicitly: lms load ${unloaded[0].id} -c ${unloaded[0].dshContextWindow ?? 500000} --parallel <maxActiveSubagents> --ttl 86400 (an explicit load did not evict the embedding model on 2026-12-26).`
      : short.length ? `The DSH contextWindow (${short[0].dshContextWindow}) exceeds the loaded context (${short[0].loadedContext}); reload with -c ≥ the window or lower contextWindow.` : '',
    evidence: rows,
  })
}

function gToolUse(f) {
  const id = 'lms.tool_use'
  const title = 'The loaded model advertises tool use'
  const why = 'DSH subagents act only through tool calls; a model without tool-use support (or a runtime that does not parse tool calls) answers in prose and the child can never write a file.'
  if (!f.lms.reachable || !f.route?.models?.length) return skip(id, 'lms', title, 'server not reachable or no route models')
  const rows = f.route.models.map(m => ({ id: m.id, trained: v1Model(f, m.id)?.capabilities?.trained_for_tool_use ?? v1Model(f, m.id)?.trained_for_tool_use ?? null, v0Caps: f.lms.models.v0.models.find(x => x.id === m.id)?.capabilities ?? null }))
  const bad = rows.filter(r => r.trained === false && !(Array.isArray(r.v0Caps) && r.v0Caps.includes('tool_use')))
  return gate(id, 'lms', title, bad.length ? 'fail' : 'pass', {
    observed: rows.map(r => `${r.id}: trained_for_tool_use=${r.trained ?? 'unknown'}; v0 capabilities ${JSON.stringify(r.v0Caps)}`).join('; '),
    expected: 'trained_for_tool_use true (or tool_use in capabilities)', why,
    hint: bad.length ? 'Pick a tool-use-trained variant/model for the worker route.' : '',
    evidence: rows,
  })
}

function gProbeToolCall(f) {
  const id = 'lms.probe.tool_call'
  const title = 'Live probe: a tool call round-trips at the route\'s default reasoning effort'
  const why = 'This is the request DSH actually makes (tool schema + reasoning_effort). It proves the server accepts the effort spelling and returns parseable tool_calls, and it measures the per-step latency workers will see.'
  const p = f.lms.probes?.toolCall
  if (!p) return skip(id, 'lms', title, 'server not reachable or no model')
  const ok = p.ok && p.toolCalls.length > 0
  const status = !ok ? 'fail' : p.ms > 5000 ? 'warn' : 'pass'
  return gate(id, 'lms', title, status, {
    observed: `HTTP ${p.status}, ${p.ms} ms, finish ${p.finish ?? '?'}, tool_calls ${p.toolCalls.length}, reasoning ${p.reasoningTokens ?? '?'} tok${p.error ? `, error ${p.error}` : ''}`,
    expected: 'HTTP 200 with ≥ 1 tool call within 5 s',
    why, hint: !ok ? (p.error ?? 'No tool call returned: check the effort spelling (dsh.lmstudio.reasoning_efforts) and that the model is tool-use trained.') : 'Slow first answer: a cold prompt cache or JIT load; later steps are faster.',
    evidence: p,
  })
}

function gProbeThinkingOff(f) {
  const id = 'lms.probe.thinking_off'
  const title = 'Live probe: reasoning_effort "off" really disables thinking'
  const why = 'Workers on a local model should run with thinking off (see dsh.lmstudio.default_reasoning). The probe sends the model\'s `off` spelling and expects 0 reasoning tokens while tool calls still work; a server that ignores the field leaves thinking on and the spiral risk in place.'
  const p = f.lms.probes?.toolCallOff
  if (!p) return skip(id, 'lms', title, 'server not reachable or no model')
  const off = p.ok && (p.reasoningTokens ?? 0) === 0 && p.toolCalls.length > 0
  return gate(id, 'lms', title, off ? 'pass' : 'fail', {
    observed: `HTTP ${p.status}, reasoning ${p.reasoningTokens ?? '?'} tok, tool_calls ${p.toolCalls.length}, ${p.ms} ms${p.error ? `, error ${p.error}` : ''}`,
    expected: 'reasoning_tokens 0 and ≥ 1 tool call',
    why, hint: off ? '' : 'The `off` spelling is not honored; check reasoningEfforts.off for the model (DSH sends that wire value).',
    evidence: p,
  })
}

function gProbeParallel(f) {
  const id = 'lms.probe.parallel'
  const title = 'Live probe: two concurrent requests really run in parallel'
  const why = 'With one slot the second request waits for the first stream to finish, so two subagents interleave step by step at half speed and a long generation blocks the other child entirely.'
  const p = f.lms.probes?.parallel
  if (!p) return skip(id, 'lms', title, 'server not reachable or no model')
  const slowest = Math.max(p.aMs, p.bMs)
  const parallelOk = p.ok && slowest <= Math.max(1500, p.singleMs * 1.8)
  return gate(id, 'lms', title, p.ok ? (parallelOk ? 'pass' : 'warn') : 'fail', {
    observed: `single ${p.singleMs} ms; concurrent ${p.aMs} / ${p.bMs} ms${p.error ? `, error ${p.error}` : ''}`,
    expected: 'concurrent times ≤ ~1.8× the single time',
    why, hint: !p.ok ? (p.error ?? 'request failed') : parallelOk ? '' : 'Requests serialize: reload with --parallel ≥ the subagent concurrency you intend to run (see dsh.subagent.max_active).',
    evidence: p,
  })
}

function gModelDefaultsSampling(f) {
  const id = 'lms.model_defaults.sampling'
  const title = 'Per-model default parameters include an anti-repetition setting'
  const why = 'DSH sends no sampling parameters (GenerateOptions carries only temperature/maxTokens/stop, and the subagent tool exposes none), so every worker request uses the model\'s LM Studio defaults. With no repeat/presence penalty a stuck model falls into verbatim loops until maxTokens — 2 of 2 qwen4 workers at effort off died exactly this way (102 KB repeated text). Qwen recommends presence_penalty 1.5 against endless repetitions.'
  const entries = Object.entries(f.lms.modelDefaults ?? {})
  if (entries.length === 0) return skip(id, 'lms', title, 'no per-model default file read (server unreachable?)')
  const rows = entries.map(([modelId, file]) => {
    const op = file.exists ? (file.json?.operation?.fields ?? []) : null
    return { modelId, path: file.path, exists: file.exists, fields: op, antiRepeat: Array.isArray(op) && op.some(x => /presence.?penalty|repeat.?penalty|frequency.?penalty/i.test(String(x.key))) }
  })
  const missing = rows.filter(r => !r.antiRepeat)
  return gate(id, 'lms', title, missing.length ? 'warn' : 'pass', {
    observed: rows.map(r => `${r.modelId}: ${r.exists ? (r.fields?.length ? r.fields.map(x => `${x.key}=${JSON.stringify(x.value)}`).join(', ') : 'operation.fields empty (engine defaults)') : 'no defaults file'}`).join('; '),
    expected: 'an anti-repetition default: llm.prediction.mlx.repeatPenalty (≈1.1) on the mlx runtime, or presence_penalty (≈1.5) on llama.cpp engines',
    why,
    hint: missing.length ? `LM Studio → My Models → ${missing.map(r => r.modelId).join(', ')} → Default Parameters → add repeat_penalty ≈ 1.1 (mlx runtime; it has no presence penalty; llama.cpp engines: presence_penalty 1.5) with temperature ≈ 0.7, top_p ≈ 0.8, top_k 20. DSH cannot send these fields for you.` : '',
    evidence: rows,
    file: `${FILE.defaults}:${rows[0]?.modelId ?? ''}`,
  })
}

function gModelDefaultsLoad(f) {
  const id = 'lms.model_defaults.load'
  const title = 'Per-model load defaults (context length, speculative decoding)'
  const why = 'These defaults apply whenever LM Studio itself loads the model (GUI or JIT), but an explicit `lms load` overrides them. A speculative-decoding draft model speeds generation up; when a model starts repeating verbatim, disabling it is the first A/B to run before blaming the weights.'
  const entries = Object.entries(f.lms.modelDefaults ?? {})
  if (entries.length === 0) return skip(id, 'lms', title, 'no per-model default file read')
  const rows = entries.map(([modelId, file]) => {
    const fields = file.exists ? (file.json?.load?.fields ?? []) : null
    const pick = k => fields?.find(x => x.key === k)?.value
    return { modelId, path: file.path, exists: file.exists, contextLength: pick('llm.load.contextLength'), speculative: fields ? fields.filter(x => /^llm\.load\..*speculativeDecoding/.test(x.key) && x.value === true).map(x => x.key.replace('llm.load.', '')) : null, draftModel: pick('llm.load.llama.speculativeDecoding.draftModel') }
  })
  return gate(id, 'lms', title, 'info', {
    observed: rows.map(r => `${r.modelId}: ${r.exists ? `contextLength ${r.contextLength ?? 'default'}; speculation ${r.speculative?.length ? r.speculative.join('+') + (r.draftModel ? ` (${r.draftModel})` : '') : 'off'}` : 'no defaults file'}`).join('; '),
    expected: '—', why, hint: '', evidence: rows,
    file: `${FILE.defaults}:${rows[0]?.modelId ?? ''}`,
  })
}

function gServerConfig(f) {
  const id = 'lms.server.jit_loading'
  const title = 'LM Studio server: JIT model loading'
  const why = 'With justInTimeModelLoading on, the first request for an unloaded model loads it mid-run (slow first step) and, with unloadPreviousJITModelOnLoad, evicts the previously JIT-loaded model — on 2026-12-24 that evicted the embedding model and OpenViking extraction failed with "Engine protocol startup was aborted". Explicit `lms load` did not trigger eviction (2026-12-26).'
  const sc = f.lms.serverConfig
  if (!sc.exists) return skip(id, 'lms', title, `http-server-config.json not found (${sc.error})`)
  const jit = sc.json?.justInTimeModelLoading
  return gate(id, 'lms', title, jit ? 'info' : 'pass', {
    observed: `justInTimeModelLoading ${jit}; cors ${sc.json?.cors}; logSensitiveData ${sc.json?.logSensitiveData}; port ${sc.json?.port}`,
    expected: '—', why,
    hint: jit ? 'Prefer explicit `lms load … --ttl 86400` for the chat model and the embedding model so no request JIT-loads and evicts anything.' : '',
    evidence: sc.json,
    file: FILE.server,
  })
}

function gEmbedding(f, cfg) {
  const id = 'lms.embedding_model'
  const title = `Embedding model "${cfg.embeddingModelId}" stays loaded beside the chat model`
  const why = 'OpenViking embeds every child answer and extracts memories with the local server; when its embedding model is evicted, extraction fails until it is JIT-loaded again (and that JIT load may evict the chat model in turn).'
  if (!f.lms.reachable) return skip(id, 'lms', title, 'server not reachable')
  const v0 = f.lms.models.v0.models.find(m => m.id === cfg.embeddingModelId)
  const inst = v1Model(f, cfg.embeddingModelId)?.loaded_instances?.[0]
  const loaded = inst !== undefined || v0?.state === 'loaded'
  return gate(id, 'lms', title, loaded ? 'pass' : 'warn', {
    observed: `${cfg.embeddingModelId}: ${loaded ? 'loaded' : (v0 ? v0.state : 'not found on the server')}${typeof inst?.remaining_ttl_seconds === 'number' && inst.remaining_ttl_seconds > 0 ? ` (ttl ${Math.round(inst.remaining_ttl_seconds / 60)} min)` : ''}`,
    expected: 'loaded', why,
    hint: loaded ? '' : `Load it explicitly with a long TTL: lms load ${cfg.embeddingModelId} --ttl 86400 (a JIT-loaded embedder has a 1 h TTL and may evict the chat model when it reloads).`,
  })
}

function gProbeThinkingBudget(f) {
  const id = 'lms.probe.thinking_budget'
  const title = 'Live probe (deep): does the server honor a thinking-token budget?'
  const why = 'DSH can send a thinking budget to self-hosted endpoints (compat.thinkingTokenBudgetField), which would cap reasoning without touching maxTokens. This probe sends thinking_token_budget 50 at effort high: a server that honors it stops after ~50 reasoning tokens; one that ignores it runs to max_tokens.'
  const p = f.lms.probes?.thinkingBudget
  if (!p) return skip(id, 'lms', title, 'deep probes not requested')
  const honored = p.ok && (p.reasoningTokens ?? 1e9) <= 120
  return gate(id, 'lms', title, honored ? 'pass' : 'info', {
    observed: `HTTP ${p.status}, reasoning ${p.reasoningTokens ?? '?'} / completion ${p.completionTokens ?? '?'} tok in ${p.ms} ms`,
    expected: 'reasoning tokens ≤ ~120 when the budget is 50',
    why,
    hint: honored ? '' : 'No thinking cap is available on this server: cap damage through maxTokens and dispatch workers with reasoning_effort off.',
    evidence: p,
    deep: true,
  })
}

// ------------------------------------------------------------------ aggregate

/** Evaluates every gate in display order. Gates whose inputs are missing return a skip with the reason. */
export function buildGates(facts, { deep = false } = {}) {
  const cfg = { lmstudioRoute: facts.route?.key ?? 'lmstudio', embeddingModelId: facts.embeddingModelId ?? 'text-embedding-bge-m3' }
  const gates = [
    gConfigSource(facts),
    gRoute(facts, cfg),
    gMaxTokens(facts),
    gEfforts(facts),
    gDefaultReasoning(facts),
    gDefaultModel(facts),
    gAllowedModels(facts),
    gMaxActive(facts),
    gCredentials(facts),
    gDeaths(facts),
    gReachable(facts),
    gLoaded(facts),
    gToolUse(facts),
    gProbeToolCall(facts),
    gProbeThinkingOff(facts),
    gProbeParallel(facts),
    gModelDefaultsSampling(facts),
    gModelDefaultsLoad(facts),
    gServerConfig(facts),
    gEmbedding(facts, cfg),
    gProbeThinkingBudget(facts),
  ]
  return deep ? gates : gates.filter(g => !g.deep || g.status !== 'skip')
}
