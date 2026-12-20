/**
 * eda-agent-tools — DSH Host plugin that exposes the eda-cad-builder long-run
 * operating experience as agent tools.
 *
 * Tools:
 * - `eda_runs_status`  One-shot health snapshot of every long run (tmux
 *                      sessions, `_builds/*.log` freshness + EXIT markers,
 *                      regression-suite progress). Replaces the sleep-poll
 *                      loop: call this instead of `sleep 300; tail ...`.
 * - `eda_run_log`      Bounded tail of one `_builds` log (main or per-suite).
 *
 * Both tools are read-only; they never start, stop, or write anything.
 */

import { execFile } from 'node:child_process'
import { promisify } from 'node:util'
import { readdir, stat } from 'node:fs/promises'
import { join } from 'node:path'

const execFileP = promisify(execFile)

const DEFAULT_REPO = '/Users/huangziyu/proj/eda-cad-builder'

/** Truncate a line to a model-friendly width. */
function clip(text, max = 120) {
  const line = String(text ?? '').replace(/\s+/g, ' ').trim()
  return line.length <= max ? line : line.slice(0, max - 1) + '…'
}

/** Age of a file in whole seconds, or null when it cannot be stated. */
async function ageSecOf(path, nowMs) {
  try {
    const st = await stat(path)
    return Math.max(0, Math.round((nowMs - st.mtimeMs) / 1000))
  } catch {
    return null
  }
}

/** Read the last N non-empty lines of a file (bounded tail). */
async function tailLines(path, n) {
  const { stdout } = await execFileP('tail', ['-n', String(n), path], {
    maxBuffer: 256 * 1024,
    timeout: 5_000,
  })
  return stdout
}

/** List tmux sessions as `{name, createdSec}`. */
async function listTmux() {
  try {
    const { stdout } = await execFileP('tmux', ['ls'], { timeout: 5_000, maxBuffer: 64 * 1024 })
    return stdout.split('\n').filter(Boolean).map(row => {
      const m = /^(.+?): (\d+) windows \(created (.+)\)$/.exec(row.trim())
      return m
        ? { name: m[1], windows: Number(m[2]), created: m[3] }
        : { name: clip(row, 60) }
    })
  } catch (err) {
    // exit code 1 = server running with no sessions; anything else = no server.
    if (err.code === 1) return []
    return [{ error: clip(err.message, 80) }]
  }
}

/** Summarize one `_builds` log: freshness, tail, EXIT marker. */
async function summarizeLog(path, nowMs) {
  const age = await ageSecOf(path, nowMs)
  let tailText = ''
  try {
    tailText = await tailLines(path, 3)
  } catch {
    tailText = '(unreadable)'
  }
  const rows = tailText.split('\n').map(l => clip(l, 110)).filter(Boolean).slice(-3)
  const exitMatch = /EXIT=(\d+)/.exec(tailText)
  return {
    log: path,
    ageSec: age,
    finished: exitMatch !== undefined,
    exitCode: exitMatch !== undefined ? Number(exitMatch[1]) : null,
    tail: rows,
  }
}

/**
 * Snapshot every top-level `_builds/*.log` that was touched in the last
 * `freshSec` seconds (default 2h), plus tmux and regression progress.
 */
async function runsStatus(repo, freshSec) {
  const now = Date.now()
  const builds = join(repo, '_builds')
  const result = { repo, tmux: [], activeLogs: [], regression: null }
  result.tmux = await listTmux()

  let names = []
  try {
    names = (await readdir(builds)).filter(n => n.endsWith('.log'))
  } catch (err) {
    result.activeLogs = [{ error: `_builds unreadable: ${clip(err.message, 80)}` }]
  }

  const summarized = []
  for (const name of names) {
    const path = join(builds, name)
    const age = await ageSecOf(path, now)
    if (age === null || age > freshSec) continue
    summarized.push(summarizeLog(path, now))
  }
  result.activeLogs = (await Promise.all(summarized)).sort((a, b) => (a.ageSec ?? 1e12) - (b.ageSec ?? 1e12))

  // Regression per-suite progress: count + newest suite log.
  const rlogs = join(builds, 'regression-work', 'logs')
  try {
    const entries = await readdir(rlogs)
    let newestEntry = null
    for (const n of entries) {
      const age = await ageSecOf(join(rlogs, n), now)
      if (age !== null && (newestEntry === null || age < newestEntry.age)) newestEntry = { log: n, ageSec: age }
    }
    result.regression = { suiteLogs: entries.length, ...newestEntry !== null ? { newest: newestEntry } : {} }
  } catch {
    result.regression = { suiteLogs: 0 }
  }
  return result
}

function textStatus(v) {
  const out = []
  out.push(`repo: ${v.repo}`)
  out.push(`tmux: ${v.tmux.length === 0 ? '(no sessions)' : ''}`)
  for (const s of v.tmux) out.push(`  ${s.name}${s.windows !== undefined ? ` (${s.windows} windows, created ${s.created})` : s.error ? ` — ${s.error}` : ''}`)
  if (v.activeLogs.length === 0) out.push('active _builds logs (fresh): none')
  for (const l of v.activeLogs) {
    out.push(`${l.finished ? `[EXIT=${l.exitCode}]` : `[running, idle ${l.ageSec}s]`} ${l.log.split('/').slice(-2).join('/')}`)
    for (const row of l.tail) out.push(`  | ${row}`)
  }
  if (v.regression) out.push(`regression suite logs: ${v.regression.suiteLogs}${v.regression.newest !== undefined ? `, newest: ${v.regression.newest.log} (age ${v.regression.newest.ageSec}s)` : ''}`)
  out.push('interpretation: EXIT=0 means finished-clean; EXIT=1+ means failed; a log with no EXIT line and low idle age is still progressing; a log with no EXIT line and large idle age is likely stuck.')
  return out.join('\n')
}

const statusTool = {
  name: 'eda_runs_status',
  host: 'independent',
  description:
    'One-shot health snapshot of long-running EDA work in the eda-cad-builder repo: live tmux sessions, freshness and last lines of every recently-active `_builds/*.log` (including `EXIT=` completion markers), and per-suite regression progress. Read-only. Use this instead of shelling `sleep N; tail _builds/*.log` poll loops — one call replaces a poll step, and when everything is still mid-run, wait with one bash `sleep` (240-300s) before the next call instead of re-polling immediately.',
  parameters: {
    type: 'object',
    additionalProperties: false,
    properties: {
      repo: {
        type: 'string',
        description: 'Repository root. Defaults to the eda-cad-builder checkout; only set it when inspecting another tree.',
      },
      freshSec: {
        type: 'integer',
        description: 'Report only logs modified within this many seconds. Default 7200 (2h); lower it to focus on just-active logs.',
      },
    },
  },
  isConcurrencySafe: () => true,
  timeoutMs: 15_000,
  output: {
    schema: {
      type: 'object',
      additionalProperties: false,
      required: ['tmuxSessions', 'activeLogs', 'regressionSuiteLogs', 'anyRunning', 'text'],
      properties: {
        tmuxSessions: { type: 'integer' },
        activeLogs: { type: 'integer' },
        regressionSuiteLogs: { type: 'integer' },
        anyRunning: { type: 'boolean' },
        text: { type: 'string' },
      },
    },
    render: (_args, value) => [{ type: 'text', text: value.text }],
  },
  guidance: {
    order: 'TOOL_WORKFLOW',
    text: tools => `Long EDA runs (baseline, full build, Linux docker test) live in tmux and write to \`_builds/<what>.log\`; an \`EXIT=<n>\` line at the log tail is the completion marker. Check them with ${tools.join(', ')} instead of poll-loops; do not kill tmux sessions or \`rm -rf\` shared directories such as \`output/stage\`.`,
  },
  async execute(args, exec) {
    const repo = typeof args?.repo === 'string' && args.repo !== '' ? args.repo : DEFAULT_REPO
    const freshSec = Number.isFinite(args?.freshSec) && args.freshSec > 0 ? args.freshSec : 7200
    const value = await runsStatus(repo, freshSec)
    const active = value.activeLogs.filter(l => !l.finished && (l.ageSec ?? 1e12) < 300)
    return {
      tmuxSessions: value.tmux.length,
      activeLogs: value.activeLogs.length,
      regressionSuiteLogs: value.regression?.suiteLogs ?? 0,
      anyRunning: value.tmux.length > 0 || active.length > 0,
      text: textStatus(value),
    }
  },
}

const logTool = {
  name: 'eda_run_log',
  host: 'independent',
  description:
    'Read a bounded tail of one EDA build log. `name` is a file under `_builds/` (e.g. `baseline-local-tl3.log`) or, with area `regression`, under `_builds/regression-work/logs/` (e.g. `e2e__serv-ecp5.log`). Use after `eda_runs_status` to inspect a suspicious log; never request more than 200 lines.',
  parameters: {
    type: 'object',
    additionalProperties: false,
    required: ['name'],
    properties: {
      name: { type: 'string', description: 'Log file name (basename; directories are not allowed).' },
      lines: { type: 'integer', description: 'Tail size, 1-200. Default 40.' },
      area: { type: 'string', enum: ['main', 'regression'], description: '`main` = `_builds/` (default); `regression` = `_builds/regression-work/logs/`.' },
      repo: { type: 'string', description: 'Repository root override.' },
    },
  },
  isConcurrencySafe: () => true,
  timeoutMs: 10_000,
  output: {
    schema: {
      type: 'object',
      additionalProperties: false,
      required: ['path', 'text'],
      properties: {
        path: { type: 'string' },
        text: { type: 'string' },
      },
    },
    render: (_args, value) => [{ type: 'text', text: value.text }],
  },
  async execute(args) {
    if (typeof args?.name !== 'string' || args.name === '' || args.name.includes('/') || args.name.includes('..')) {
      throw new Error('eda_run_log: `name` must be a single log-file basename')
    }
    const repo = typeof args?.repo === 'string' && args.repo !== '' ? args.repo : DEFAULT_REPO
    const dir = args?.area === 'regression'
      ? join(repo, '_builds', 'regression-work', 'logs')
      : join(repo, '_builds')
    const path = join(dir, args.name)
    const lines = Math.min(200, Math.max(1, Number.isFinite(args?.lines) ? args.lines : 40))
    const text = await tailLines(path, lines)
    const clipped = text.split('\n').map(l => clip(l, 200)).join('\n')
    return { path, text: clipped }
  },
}

export const inject = ['tools']

export function apply(ctx) {
  const disposers = [
    ctx.tools.register(statusTool),
    ctx.tools.register(logTool),
  ]
  return ctx.effect(() => () => {
    for (const dispose of disposers) dispose()
  })
}
