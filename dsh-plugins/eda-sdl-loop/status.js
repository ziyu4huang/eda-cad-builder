/**
 * @local/eda-sdl-loop/status — Host-level read-only tool reporting whether the
 * SDL worker seal is live, so an orchestrator can check it after a probe and a
 * user can see why a worker does or does not see a tool.
 */

import { state } from './lib/seal-state.js'

const tool = {
  name: 'eda_sdl_loop_status',
  host: 'independent',
  description:
    'Whether the SDL worker seal is live: agents composed under the `sdl-worker` preset get only its own tools (bash, file tools, glob/grep, jobs, skill) — every inherited Host tool is masked and agent-own tools such as computer use are denied — with the worker contract as persona; `sdl_dispatch` starts children under that preset by default. The seal is applied per agent at creation, so it reports `armed` until the first worker was composed. Read-only.',
  parameters: {
    type: 'object',
    additionalProperties: false,
    properties: {},
  },
  isConcurrencySafe: () => true,
  timeoutMs: 5_000,
  output: {
    schema: {
      type: 'object',
      additionalProperties: false,
      required: ['seal', 'armed', 'workerPreset', 'dispatchTool', 'text'],
      properties: {
        seal: { type: 'string' },
        armed: { type: 'boolean' },
        agentsSealed: { type: 'integer' },
        since: { type: 'string' },
        workerTools: { type: 'array', items: { type: 'string' } },
        error: { type: 'string' },
        workerPreset: { type: 'string' },
        dispatchTool: { type: 'string' },
        text: { type: 'string' },
      },
    },
    render: (_args, value) => [{ type: 'text', text: value.text }],
  },
  async execute() {
    const s = state.seal
    const armed = s.status === 'armed' || s.status === 'applied'
    const lines = [
      `worker preset ${state.workerPreset}: ${s.status}${s.at ? ` since ${s.at}` : ''}; ${state.agentsSealed} agent(s) sealed so far${state.lastSealAt && state.agentsSealed > 0 ? ` (last ${state.lastSealAt})` : ''}`,
      `worker catalog: ${state.workerTools.length > 0 ? state.workerTools.join(', ') : 'bash, read, write, edit, apply_patch, read_image, glob, grep, job_*, skill'} — plus the worker-contract persona and AGENTS.md; everything inherited is masked, computer use is denied`,
      `dispatch tool: ${state.dispatchTool} (spawn provider; children default to ${state.workerPreset}; standard is selectable for an unsealed child)`,
    ]
    if (state.lastSealError !== null) lines.push(`last seal error: ${state.lastSealError}`)
    return {
      seal: s.status,
      armed,
      agentsSealed: state.agentsSealed,
      ...(s.at ? { since: s.at } : {}),
      workerTools: state.workerTools,
      ...(state.lastSealError !== null ? { error: state.lastSealError } : {}),
      workerPreset: state.workerPreset,
      dispatchTool: state.dispatchTool,
      text: lines.join('\n'),
    }
  },
}

export const inject = ['tools']

export function apply(ctx) {
  return ctx.effect(() => ctx.tools.register(tool))
}
