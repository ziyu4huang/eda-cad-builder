/**
 * @local/eda-sdl-loop — preset-scoped worker seal.
 *
 * Mounted inside the `sdl-worker` preset (see cordis.patch.yml). For every
 * agent composed under that preset it masks every tool the agent inherits
 * except the preset's own catalog — web search/fetch, the MCP memory tools,
 * delegation, schedule, quota, EDA status, team tools — and guards the
 * agent-own tools a mask cannot reach (computer use). The worker contract
 * lives in the preset's persona; this plugin makes its "no web / no
 * delegation / no outside tools" clauses structural instead of prose.
 *
 * Why the restriction is filed in the AGENT scope, not the preset scope:
 * `tools.restrict()` keeps "the scope's own registrations" visible only for
 * the scope it is filed in. From a worker's scope the preset's tools are
 * inherited too, so a preset-scope `allow: []` mask also removed bash and the
 * file tools (verified live 2026-12-26). An agent-scope allow-list names the
 * preset's tools, which ARE inherited there, and denies everything else by
 * default — including Host tools added after this bundle was written.
 */

import { state } from './lib/seal-state.js'

/** Everything the sdl-worker preset registers itself — the whole worker catalog. */
const WORKER_TOOLS = [
  'bash',
  'read', 'write', 'edit', 'apply_patch', 'read_image',
  'glob', 'grep',
  'job_kill', 'job_list', 'job_output',
  'skill',
]

/** Agent-own tools a mask cannot reach (`tools.restrict()` skips the agent's own scope). */
const DENIED_OWN = new Set(['cua_run_code', 'web_search', 'web_fetch', 'sdl_dispatch', 'subagent', 'subagent_fork', 'workflow'])

function ownToolDenied(name) {
  return DENIED_OWN.has(name) || name.startsWith('mcp__')
}

/**
 * Seal one agent: allow only the preset's tools, then deny agent-own tools.
 * Returns the names that were actually allowed.
 */
function seal(agent, tools) {
  let allowed = WORKER_TOOLS
  try {
    tools.restrict({ allow: allowed })
  } catch (err) {
    // An `allow` name must be inherited; drop the ones this composition lacks and retry once.
    const known = /known inherited tools: (.*)$/.exec(String(err?.message ?? err))
    if (known === null) throw err
    const inherited = new Set(known[1].split(', ').filter(Boolean))
    allowed = WORKER_TOOLS.filter(name => inherited.has(name))
    tools.restrict({ allow: allowed })
  }
  tools.guard(exec =>
    ownToolDenied(exec.name)
      ? `sealed ${state.workerPreset} worker: \`${exec.name}\` is not available in this preset`
      : undefined)
  return allowed
}

export const inject = ['tools']

export function apply(ctx) {
  state.seal = { status: 'armed', at: new Date().toISOString(), preset: state.workerPreset }
  // A preset-scoped listener receives the events of agents composed below it.
  return ctx.on('agent/created', ({ agent }) => {
    try {
      const allowed = seal(agent, agent.ctx.tools)
      state.seal = { status: 'applied', at: new Date().toISOString(), preset: state.workerPreset }
      state.workerTools = allowed
      state.agentsSealed += 1
      state.lastSealAt = state.seal.at
      state.lastSealError = null
    } catch (err) {
      const error = String(err?.message ?? err)
      state.seal = { status: 'failed', at: new Date().toISOString(), preset: state.workerPreset }
      state.lastSealError = error
      console.error(`[eda-sdl-loop] worker seal FAILED for one agent (${state.workerPreset} not sealed): ${error}`)
    }
  })
}
