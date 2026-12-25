/**
 * eda-agent-tools — DSH Host plugin that exposes the eda-cad-builder long-run
 * operating experience as agent tools.
 *
 * Tools (all read-only; they never start, stop, or write anything):
 * - `eda_runs_status`  One-shot health snapshot of every long run: tmux
 *                      sessions paired with their logs, `_builds/*.log`
 *                      freshness + EXIT markers + running/stalled verdicts,
 *                      docker containers, and the launch ledger's unresolved
 *                      START rows (the F5 "failed build unnoticed for 21 h"
 *                      class — a START row with no FINISH and no EXIT line).
 * - `eda_run_log`      Bounded tail of one `_builds` log (main or per-suite);
 *                      `name: "newest"` tails the most recently written log.
 * - `eda_run_wait`     Bounded read-only wait for an `EXIT=` marker on one
 *                      log, polling in-process — replaces the hand-rolled
 *                      `for i in …; do grep EXIT; sleep 5; done` bash loops.
 * - `eda_sdl5_status`  Read-only snapshot of the SDL5 agent sweep state
 *                      (`_builds/sdl5/ledger.tsv` + waves + workdirs):
 *                      verdict aggregate, in-flight attempts with idle time,
 *                      next tasks to dispatch. Collecting stays in the repo
 *                      (`tools/agentbench/sdl5-status.sh collect`).
 */

import { execFile } from 'node:child_process'
import { promisify } from 'node:util'
import { readdir, readFile, stat } from 'node:fs/promises'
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

async function mtimeMsOf(path) {
  try {
    return (await stat(path)).mtimeMs
  } catch {
    return null
  }
}

async function existsP(path) {
  try {
    await stat(path)
    return true
  } catch {
    return false
  }
}

/** Read a text file, or null when it is missing/unreadable. */
async function readText(path) {
  try {
    return await readFile(path, 'utf8')
  } catch {
    return null
  }
}

/** Parse a small TSV file into rows of fields (null when missing). */
function parseTSV(text) {
  return (text ?? '').split('\n').filter(l => l !== '').map(l => l.split('\t'))
}

/** Read the last N lines of a file (bounded tail). */
async function tailLines(path, n) {
  const { stdout } = await execFileP('tail', ['-n', String(n), path], {
    maxBuffer: 256 * 1024,
    timeout: 5_000,
  })
  return stdout
}

function exitOf(tailText) {
  const m = /EXIT=(\d+)/.exec(tailText)
  return m !== null ? Number(m[1]) : null
}

/** List tmux sessions as `{name, windows, created}` (or one error row). */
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

/** List running docker containers (empty when docker is absent or down). */
async function listDocker() {
  try {
    const { stdout } = await execFileP(
      'docker', ['ps', '--format', '{{.Names}}\t{{.Image}}\t{{.Status}}'],
      { timeout: 5_000, maxBuffer: 64 * 1024 },
    )
    return stdout.split('\n').filter(Boolean).slice(0, 5).map(row => {
      const [name, image, status] = row.split('\t')
      return { name, image, status }
    })
  } catch {
    return []
  }
}

/** Resolve one log path: a basename under the area dir, or `"newest"`. */
async function resolveLogPath(repo, name, area, tool) {
  const dir = area === 'regression'
    ? join(repo, '_builds', 'regression-work', 'logs')
    : join(repo, '_builds')
  if (name !== 'newest') {
    if (name.includes('/') || name.includes('..')) {
      throw new Error(`${tool}: \`name\` must be a single log-file basename or "newest"`)
    }
    return join(dir, name)
  }
  let entries
  try {
    entries = await readdir(dir)
  } catch (err) {
    throw new Error(`${tool}: cannot list ${dir}: ${clip(err.message, 80)}`)
  }
  let best = null
  for (const n of entries.filter(n => n.endsWith('.log'))) {
    const mtimeMs = await mtimeMsOf(join(dir, n))
    if (mtimeMs !== null && (best === null || mtimeMs > best.mtimeMs)) {
      best = { path: join(dir, n), mtimeMs }
    }
  }
  if (best === null) throw new Error(`${tool}: no *.log found in ${dir}`)
  return best.path
}

/** Summarize one `_builds` log: freshness, tail, EXIT marker, verdict. */
async function summarizeLog(path, nowMs, stallSec) {
  const age = await ageSecOf(path, nowMs)
  let tailText = ''
  try {
    tailText = await tailLines(path, 3)
  } catch {
    tailText = '(unreadable)'
  }
  const rows = tailText.split('\n').map(l => clip(l, 110)).filter(Boolean).slice(-3)
  const exitCode = exitOf(tailText)
  const state = exitCode !== null
    ? (exitCode === 0 ? 'finished-ok' : 'finished-fail')
    : ((age ?? 1e12) < stallSec ? 'running' : 'stalled')
  return {
    log: path,
    ageSec: age,
    finished: exitCode !== null,
    exitCode,
    state,
    tail: rows,
  }
}

/** Newest `_builds/<what>-*.log`, or null (eda-resume.sh pairing rule). */
async function newestLogForWhat(repo, what) {
  let entries
  try {
    entries = await readdir(join(repo, '_builds'))
  } catch {
    return null
  }
  let best = null
  for (const n of entries.filter(n => n.startsWith(`${what}-`) && n.endsWith('.log'))) {
    const mtimeMs = await mtimeMsOf(join(repo, '_builds', n))
    if (mtimeMs !== null && (best === null || mtimeMs > best.mtimeMs)) {
      best = join(repo, '_builds', n)
    }
  }
  return best
}

/**
 * Launch-ledger state (`_builds/ledger.tsv`: ts/what/START|FINISH/rc/HEAD/log):
 * recent rows plus every START without a FINISH row, classified with the
 * eda-resume.sh rule: running (tmux session alive) / ended-log-exit (EXIT line
 * present, FINISH row lost) / interrupted (no EXIT line — crashed or killed).
 */
async function ledgerState(repo, edaWhats) {
  const text = await readText(join(repo, '_builds', 'ledger.tsv'))
  if (text === null) return { present: false, recent: [], unresolved: [] }
  const rows = parseTSV(text)
  const finishedWhats = new Set(rows.filter(r => r[2] === 'FINISH').map(r => r[1]))
  const started = new Map()
  for (const r of rows) if (r[2] === 'START') started.set(r[1], r[0])
  const unresolved = []
  for (const [what, ts] of started) {
    if (finishedWhats.has(what)) continue
    if (edaWhats.includes(what)) {
      unresolved.push({ what, ts, state: 'running' })
      continue
    }
    const log = await newestLogForWhat(repo, what)
    let tailText = ''
    if (log !== null) tailText = await tailLines(log, 30).catch(() => '')
    const exitCode = exitOf(tailText)
    unresolved.push({
      what,
      ts,
      state: exitCode !== null ? 'ended-log-exit' : 'interrupted',
      ...(exitCode !== null ? { exitCode } : {}),
      ...(log !== null ? { log } : {}),
    })
  }
  return { present: true, recent: rows.slice(-6), unresolved }
}

/**
 * Snapshot every top-level `_builds/*.log` touched within the last `freshSec`
 * seconds (default 2h), plus tmux (paired with logs), docker, the launch
 * ledger's unresolved START rows, and regression progress.
 */
async function runsStatus(repo, freshSec, stallSec) {
  const now = Date.now()
  const builds = join(repo, '_builds')
  const tmux = await listTmux()
  const docker = await listDocker()
  const edaWhats = tmux.filter(s => typeof s.name === 'string' && s.name.startsWith('eda-')).map(s => s.name.slice(4))

  // Pair each eda-* session with its newest matching log.
  for (const s of tmux) {
    if (typeof s.name === 'string' && s.name.startsWith('eda-')) {
      const what = s.name.slice(4)
      const log = await newestLogForWhat(repo, what)
      if (log !== null) s.log = await summarizeLog(log, now, stallSec)
    }
  }

  const ledger = await ledgerState(repo, edaWhats)

  let names = []
  try {
    names = (await readdir(builds)).filter(n => n.endsWith('.log'))
  } catch (err) {
    names = []
    ledger.readError = `_builds unreadable: ${clip(err.message, 80)}`
  }
  const summarized = []
  for (const name of names) {
    const path = join(builds, name)
    const age = await ageSecOf(path, now)
    if (age === null || age > freshSec) continue
    summarized.push(summarizeLog(path, now, stallSec))
  }
  const activeLogs = (await Promise.all(summarized)).sort((a, b) => (a.ageSec ?? 1e12) - (b.ageSec ?? 1e12))

  // Regression per-suite progress: count + newest suite log.
  const rlogs = join(builds, 'regression-work', 'logs')
  let regression = { suiteLogs: 0 }
  try {
    const entries = await readdir(rlogs)
    let newestEntry = null
    for (const n of entries) {
      const age = await ageSecOf(join(rlogs, n), now)
      if (age !== null && (newestEntry === null || age < newestEntry.age)) newestEntry = { log: n, ageSec: age }
    }
    regression = { suiteLogs: entries.length, ...(newestEntry !== null ? { newest: newestEntry } : {}) }
  } catch {
    // no regression work dir
  }

  return { repo, tmux, docker, ledger, activeLogs, regression }
}

function textStatus(v) {
  const out = []
  out.push(`repo: ${v.repo}`)
  out.push(`tmux: ${v.tmux.length === 0 ? '(no sessions)' : ''}`)
  for (const s of v.tmux) {
    if (s.error !== undefined) {
      out.push(`  error — ${s.error}`)
      continue
    }
    let row = `  ${s.name}${s.windows !== undefined ? ` (${s.windows} windows, created ${s.created})` : ''}`
    if (s.log !== undefined) {
      row += ` → ${s.log.log.split('/').slice(-1)[0]} [${s.log.state}`
      row += s.log.exitCode !== null ? ` EXIT=${s.log.exitCode}, idle ${s.log.ageSec}s]` : `, idle ${s.log.ageSec}s]`
    }
    out.push(row)
  }
  out.push(`docker: ${v.docker.length === 0 ? '(none)' : ''}`)
  for (const c of v.docker) out.push(`  ${c.name} | ${c.image} | ${c.status}`)
  const bad = v.ledger.unresolved.filter(u => u.state !== 'running')
  if (!v.ledger.present) out.push('ledger: (no _builds/ledger.tsv — 舊式執行;launch via tools/eda-run.sh)')
  else {
    out.push(`ledger (last ${v.ledger.recent.length}):`)
    for (const r of v.ledger.recent) out.push(`  ${clip(r.join(' | '), 150)}`)
    if (v.ledger.unresolved.length === 0) out.push('ledger unresolved START rows: none')
    else out.push('ledger unresolved START rows (no FINISH row):')
    for (const u of v.ledger.unresolved) {
      if (u.state === 'running') out.push(`  RUNNING     ${u.what} (tmux eda-${u.what} alive, started ${u.ts})`)
      else if (u.state === 'ended-log-exit') out.push(`  ENDED       ${u.what} EXIT=${u.exitCode} (FINISH row lost — tmux died before ledger write; treat as done)`)
      else out.push(`  INTERRUPTED ${u.what} started ${u.ts} — log has no EXIT line → do not blindly relaunch; resume per tools/eda-resume.sh (BUILD_START=<last done comp>)`)
    }
  }
  if (v.ledger.readError !== undefined) out.push(`  ${v.ledger.readError}`)
  if (v.activeLogs.length === 0) out.push('active _builds logs (fresh): none')
  for (const l of v.activeLogs) {
    out.push(`  [${l.state}${l.finished ? ` EXIT=${l.exitCode}` : `, idle ${l.ageSec}s`}] ${l.log.split('/').slice(-2).join('/')}`)
    for (const row of l.tail) out.push(`    | ${row}`)
  }
  if (v.regression !== undefined) {
    out.push(`regression suite logs: ${v.regression.suiteLogs}${v.regression.newest !== undefined ? `, newest: ${v.regression.newest.log} (age ${v.regression.newest.ageSec}s)` : ''}`)
  }
  out.push('interpretation: EXIT=0 finished-clean; EXIT=1+ failed; no EXIT + low idle = progressing; no EXIT + high idle = stalled; INTERRUPTED ledger row = crashed before EXIT (never blindly relaunch — resume protocol).')
  return out.join('\n')
}

const statusTool = {
  name: 'eda_runs_status',
  host: 'independent',
  description:
    'One-shot health snapshot of long-running EDA work in the eda-cad-builder repo: live tmux sessions paired with their logs, freshness and last lines of every recently-active `_builds/*.log` (with `EXIT=` completion markers and a running/stalled verdict), running docker containers, the launch ledger `_builds/ledger.tsv` recent rows plus unresolved START rows (interrupted runs that never wrote an EXIT line), and per-suite regression progress. Read-only. Use this instead of shelling `sleep N; tail _builds/*.log` poll loops — one call replaces a poll step and answers the resume-protocol question "is anything running, and did an earlier run die unnoticed". When everything is still mid-run, wait with `eda_run_wait` or one bash `sleep` (240-300s) before the next call.',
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
      stallSec: {
        type: 'integer',
        description: 'Idle age (seconds) at which a log without an EXIT line is classified `stalled` instead of `running`. Default 300.',
      },
    },
  },
  isConcurrencySafe: () => true,
  timeoutMs: 15_000,
  output: {
    schema: {
      type: 'object',
      additionalProperties: false,
      required: ['tmuxSessions', 'activeLogs', 'regressionSuiteLogs', 'dockerContainers', 'unresolvedStarts', 'anyRunning', 'text'],
      properties: {
        tmuxSessions: { type: 'integer' },
        activeLogs: { type: 'integer' },
        regressionSuiteLogs: { type: 'integer' },
        dockerContainers: { type: 'integer' },
        unresolvedStarts: { type: 'integer' },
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
  async execute(args) {
    const repo = typeof args?.repo === 'string' && args.repo !== '' ? args.repo : DEFAULT_REPO
    const freshSec = Number.isFinite(args?.freshSec) && args.freshSec > 0 ? args.freshSec : 7200
    const stallSec = Number.isFinite(args?.stallSec) && args.stallSec > 0 ? args.stallSec : 300
    const value = await runsStatus(repo, freshSec, stallSec)
    const freshActive = value.activeLogs.filter(l => !l.finished && (l.ageSec ?? 1e12) < stallSec)
    const interrupted = value.ledger.unresolved.filter(u => u.state === 'interrupted').length
    return {
      tmuxSessions: value.tmux.filter(s => s.error === undefined).length,
      activeLogs: value.activeLogs.length,
      regressionSuiteLogs: value.regression?.suiteLogs ?? 0,
      dockerContainers: value.docker.length,
      unresolvedStarts: value.ledger.unresolved.length,
      anyRunning: value.tmux.some(s => s.error === undefined) || freshActive.length > 0,
      text: textStatus(value),
    }
  },
}

const logTool = {
  name: 'eda_run_log',
  host: 'independent',
  description:
    'Read a bounded tail of one EDA build log. `name` is a file under `_builds/` (e.g. `baseline-local-tl3.log`), a file under `_builds/regression-work/logs/` when `area` is `regression` (e.g. `e2e__serv-ecp5.log`), or the literal `newest` for the most recently modified log in the chosen area. Use after `eda_runs_status` to inspect a suspicious log; never request more than 200 lines.',
  parameters: {
    type: 'object',
    additionalProperties: false,
    required: ['name'],
    properties: {
      name: { type: 'string', description: 'Log file name (basename or `newest`; directories are not allowed).' },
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
    if (typeof args?.name !== 'string' || args.name === '') {
      throw new Error('eda_run_log: `name` must be a log-file basename or "newest"')
    }
    const repo = typeof args?.repo === 'string' && args.repo !== '' ? args.repo : DEFAULT_REPO
    const path = await resolveLogPath(repo, args.name, args?.area, 'eda_run_log')
    if (!(await existsP(path))) {
      throw new Error(`eda_run_log: log not found: ${path} (resolve the name with eda_runs_status first)`)
    }
    const lines = Math.min(200, Math.max(1, Number.isFinite(args?.lines) ? args.lines : 40))
    const text = await tailLines(path, lines)
    const clipped = text.split('\n').map(l => clip(l, 200)).join('\n')
    return { path, text: clipped }
  },
}

/** Sleep that wakes early on abort. Rejects with the signal's reason. */
function sleepMs(ms, signal) {
  return new Promise((resolve, reject) => {
    if (signal?.aborted) {
      reject(signal.reason ?? new Error('aborted'))
      return
    }
    const timer = setTimeout(() => {
      signal?.removeEventListener('abort', onAbort)
      resolve()
    }, ms)
    const onAbort = () => {
      clearTimeout(timer)
      reject(signal.reason ?? new Error('aborted'))
    }
    signal?.addEventListener('abort', onAbort, { once: true })
  })
}

const waitTool = {
  name: 'eda_run_wait',
  host: 'independent',
  description:
    'Bounded wait for the `EXIT=` completion marker of one EDA build log, polling the file in-process every few seconds. Resolve the log name with `eda_runs_status` first, then wait here instead of bash `for … do grep EXIT; sleep 5; done` loops. Returns as soon as the marker appears, or when `maxWaitSec` elapses with the current state so the caller can decide to wait again. The name is resolved at call start and never re-resolved. Read-only.',
  parameters: {
    type: 'object',
    additionalProperties: false,
    required: ['name'],
    properties: {
      name: { type: 'string', description: 'Log file name under the area directory, or the literal `newest` for the most recently modified log there (resolved at call start).' },
      area: { type: 'string', enum: ['main', 'regression'], description: '`main` = `_builds/` (default); `regression` = `_builds/regression-work/logs/`.' },
      maxWaitSec: { type: 'integer', description: 'Give up after this many seconds, 1-600. Default 240; staying under ~300 matches the recommended wait cadence.' },
      pollSec: { type: 'integer', description: 'Poll interval in seconds, 2-30. Default 5.' },
      repo: { type: 'string', description: 'Repository root override.' },
    },
  },
  isConcurrencySafe: () => true,
  timeoutMs: 620_000,
  output: {
    schema: {
      type: 'object',
      additionalProperties: false,
      required: ['path', 'finished', 'waitedSec', 'idleSec', 'text'],
      properties: {
        path: { type: 'string' },
        finished: { type: 'boolean' },
        exitCode: { type: 'integer' },
        waitedSec: { type: 'integer' },
        idleSec: { type: 'integer' },
        grewBytes: { type: 'integer' },
        tail: { type: 'array', items: { type: 'string' } },
        text: { type: 'string' },
      },
    },
    render: (_args, value) => [{ type: 'text', text: value.text }],
  },
  async execute(args, exec) {
    if (typeof args?.name !== 'string' || args.name === '') {
      throw new Error('eda_run_wait: `name` must be a log-file basename or "newest"')
    }
    const repo = typeof args?.repo === 'string' && args.repo !== '' ? args.repo : DEFAULT_REPO
    const maxWaitSec = Math.min(600, Math.max(1, Number.isFinite(args?.maxWaitSec) ? args.maxWaitSec : 240))
    const pollSec = Math.min(30, Math.max(2, Number.isFinite(args?.pollSec) ? args.pollSec : 5))
    const path = await resolveLogPath(repo, args.name, args?.area, 'eda_run_wait')
    if (!(await existsP(path))) {
      throw new Error(`eda_run_wait: log not found: ${path} (resolve the name with eda_runs_status first)`)
    }

    const startMs = Date.now()
    const snap = async () => {
      let size = null
      let idleSec = null
      try {
        const st = await stat(path)
        size = st.size
        idleSec = Math.max(0, Math.round((Date.now() - st.mtimeMs) / 1000))
      } catch {
        // file may have vanished mid-wait
      }
      let tailText = ''
      try {
        tailText = await tailLines(path, 5)
      } catch {
        tailText = ''
      }
      return { size, idleSec, exitCode: exitOf(tailText), tail: tailText.split('\n').map(l => clip(l, 160)).filter(Boolean).slice(-3) }
    }

    const first = await snap()
    let last = first
    let aborted = false
    while (last.exitCode === null && Date.now() - startMs < maxWaitSec * 1000) {
      try {
        await sleepMs(pollSec * 1000, exec?.signal)
      } catch {
        aborted = true
        break
      }
      last = await snap()
    }
    const waitedSec = Math.round((Date.now() - startMs) / 1000)
    const grewBytes = first.size !== null && last.size !== null ? last.size - first.size : undefined
    const verdict = last.exitCode !== null
      ? `EXIT=${last.exitCode} after ${waitedSec}s of waiting`
      : aborted
        ? `wait cancelled after ${waitedSec}s; log still has no EXIT line`
        : `no EXIT line after ${waitedSec}s (idle ${last.idleSec ?? '?'}s${grewBytes !== undefined ? `, grew ${grewBytes}B` : ''}) — call again to keep waiting or inspect with eda_run_log`
    return {
      path,
      finished: last.exitCode !== null,
      ...(last.exitCode !== null ? { exitCode: last.exitCode } : {}),
      waitedSec,
      idleSec: last.idleSec ?? 0,
      ...(grewBytes !== undefined ? { grewBytes } : {}),
      tail: last.tail,
      text: `${path}\n${verdict}${last.tail.length > 0 ? `\n${last.tail.map(l => `  | ${l}`).join('\n')}` : ''}`,
    }
  },
}

// ---------------------------------------------------------------------------
// SDL5 agent sweep (`_builds/sdl5/`) — read-only mirror of the status mode of
// tools/agentbench/sdl5-status.sh. Collecting (mutating) stays in the repo.
// ---------------------------------------------------------------------------

/** Parse a waves.tsv time `MM-DD HH:MM` into epoch ms (year-rollover safe). */
function waveTimeToMs(s) {
  const m = /^(\d{2})-(\d{2}) (\d{2}):(\d{2})$/.exec(String(s ?? ''))
  if (m === null) return null
  const now = new Date()
  const make = year => new Date(year, Number(m[1]) - 1, Number(m[2]), Number(m[3]), Number(m[4])).getTime()
  let t = make(now.getFullYear())
  if (t > Date.now() + 36 * 3600 * 1000) t = make(now.getFullYear() - 1)
  return t
}

/** Recursive file list under root, skipping entry names in `skip`. */
async function walkFiles(root, skip = new Set()) {
  const out = []
  if (!(await existsP(root))) return out
  async function rec(p) {
    let entries
    try {
      entries = await readdir(p, { withFileTypes: true })
    } catch {
      return
    }
    for (const e of entries) {
      if (skip.has(e.name)) continue
      const child = join(p, e.name)
      if (e.isDirectory()) await rec(child)
      else if (e.isFile()) out.push(child)
    }
  }
  await rec(root)
  return out
}

async function lineCount(path) {
  const text = await readText(path)
  return text === null ? 0 : text.split('\n').filter(l => l !== '').length
}

/** Last ledger status (column 3) for one task/attempt, '' when absent. */
function lastStatusFor(rows, task, attempt) {
  let last = ''
  for (const r of rows) {
    if (r[0] === task && r[1] === attempt) last = r[2] ?? ''
  }
  return last
}

async function sdl5Status(repo, nextN) {
  const dir = join(repo, '_builds', 'sdl5')
  const now = Date.now()
  const ledgerText = await readText(join(dir, 'ledger.tsv'))
  const tasksText = await readText(join(dir, 'tasks.txt'))
  if (ledgerText === null || tasksText === null) {
    return { present: false, text: `no SDL5 sweep state (${dir}/ledger.tsv or tasks.txt missing)` }
  }
  const ledger = parseTSV(ledgerText)
  const tasks = tasksText.split('\n').filter(Boolean)
  const waves = parseTSV(await readText(join(dir, 'waves.tsv')))

  // Verdict / death aggregate (mirror sdl5-status.sh awk).
  let pass = 0, fail = 0, validity = 0, compileErr = 0, tbFail = 0, timeoutN = 0, harnessErr = 0, leak = 0, rate = 0, quota = 0, stall = 0, transport = 0
  for (const r of ledger) {
    if (r[3] === 'PASS') pass++
    if (r[3] === 'FAIL') {
      fail++
      if (r[4] === 'validity') validity++
    }
    if (r[4] === 'compile-error') compileErr++
    if (r[4] === 'tb-fail') tbFail++
    if (r[4] === 'timeout') timeoutN++
    if (r[4] === 'harness-error') harnessErr++
    if (r[5] === 'LEAK') leak++
    if (r[2] === 'ratelimit') {
      rate++
      if (String(r[8] ?? '').includes('QUOTA')) quota++
    }
    if (r[2] === 'stall') stall++
    if (r[2] === 'transport-fail') transport++
  }

  // Latest dispatch time per task from waves.tsv.
  const waveMaxMs = new Map()
  for (const w of waves) {
    const ms = waveTimeToMs(w[1])
    if (ms !== null && w[2] !== undefined) {
      const cur = waveMaxMs.get(w[2])
      if (cur === undefined || ms > cur) waveMaxMs.set(w[2], ms)
    }
  }
  const dispatchedAfter = (task, briefMs) =>
    briefMs !== null && waveMaxMs.has(task) && waveMaxMs.get(task) >= briefMs - 90_000

  // In-flight workdirs: attempt dirs with no DONE and a non-terminal last row.
  let topEntries = []
  try {
    topEntries = (await readdir(dir, { withFileTypes: true })).filter(e => e.isDirectory()).map(e => e.name).sort()
  } catch {
    topEntries = []
  }
  const inFlight = []
  for (const t of topEntries) {
    let atts = []
    try {
      atts = (await readdir(join(dir, t), { withFileTypes: true })).filter(e => e.isDirectory() && /^a\d/.test(e.name)).map(e => e.name).sort()
    } catch {
      continue
    }
    for (const a of atts) {
      const d = join(dir, t, a)
      if (await existsP(join(d, 'DONE'))) continue
      const last = lastStatusFor(ledger, t, a)
      if (!(last === '' || last === 'redispatch' || last === 'stall')) continue
      const briefMs = await mtimeMsOf(join(d, 'BRIEF.md'))
      const state = dispatchedAfter(t, briefMs) ? 'dispatched' : 'staged'
      const solutionFiles = (await walkFiles(join(d, 'solution'))).length
      const workFiles = await walkFiles(d, new Set(['public', 'BRIEF.md']))
      let agentWrote = 0
      let newestWriteMs = 0
      for (const f of workFiles) {
        const m = await mtimeMsOf(f)
        if (m === null) continue
        if (briefMs !== null && m > briefMs) agentWrote++
        if (m > newestWriteMs) newestWriteMs = m
      }
      const idleSec = newestWriteMs > 0 ? Math.max(0, Math.round((now - newestWriteMs) / 1000)) : null
      inFlight.push({
        task: t,
        attempt: a,
        state,
        solutionFiles,
        agentWrote,
        selfchecks: await lineCount(join(d, 'selfcheck.jsonl')),
        ...(idleSec !== null ? { idleSec } : {}),
      })
    }
  }

  // Next-to-dispatch candidates (mirror sdl5-status.sh awk): no PASS/FAIL row,
  // last a1 row not redispatch/stall.
  const passT = new Set(), failT = new Set()
  const lastA1 = new Map()
  for (const r of ledger) {
    if (r[3] === 'PASS') passT.add(r[0])
    if (r[3] === 'FAIL') failT.add(r[0])
    if (r[1] === 'a1') lastA1.set(r[0], r[2] ?? '')
  }
  const candidates = tasks.filter(t => !passT.has(t) && !failT.has(t) && lastA1.get(t) !== 'redispatch' && lastA1.get(t) !== 'stall')
  const next = []
  for (const t of candidates.slice(0, nextN)) {
    const briefMs = await mtimeMsOf(join(dir, t, 'a1', 'BRIEF.md'))
    const dead = ledger.filter(r => r[0] === t && (r[2] === 'ratelimit' || r[2] === 'transport-fail')).length
    next.push({ task: t, state: briefMs !== null && !dispatchedAfter(t, briefMs) ? 'staged' : `dead=${dead}` })
  }

  // FAIL tasks whose round-2 feedback is ready.
  const failTasks = [...new Set(ledger.filter(r => r[3] === 'FAIL').map(r => r[0]))]
  let awaitingRound2 = 0
  for (const t of failTasks) {
    if (await existsP(join(dir, t, 'a1', 'feedback.md'))) awaitingRound2++
  }

  const oldestIdleSec = inFlight.reduce((max, e) => (e.idleSec !== undefined && e.idleSec > max ? e.idleSec : max), 0)
  const verdictTasks = new Set(ledger.filter(r => r[3] === 'PASS' || r[3] === 'FAIL').map(r => r[0]))

  const lines = []
  lines.push(`SDL5 sweep: ${tasks.length} tasks, ledger ${ledger.length} rows, waves ${waves.length} dispatches`)
  lines.push(`verdicts: PASS ${pass} | FAIL ${fail} (validity ${validity} / compile-error ${compileErr} / tb-fail ${tbFail} / timeout ${timeoutN} / harness-error ${harnessErr}) | LEAK ${leak}`)
  lines.push(`deaths: ratelimit ${rate} (quota ${quota} / concurrent ${rate - quota}) | stall ${stall} | transport-fail ${transport}`)
  lines.push(`tasks with a collected verdict: ${verdictTasks.size} / ${tasks.length}`)
  lines.push(`in-flight workdirs: ${inFlight.length}${oldestIdleSec > 0 ? `, oldest write ${Math.round(oldestIdleSec / 60)} min ago${oldestIdleSec > 2700 ? ' (SUSPECT — agent may have died; harness reports late)' : ''}` : ''}`)
  for (const e of inFlight.slice(0, 12)) {
    lines.push(`  ${e.task}/${e.attempt} ${e.state} solution_files=${e.solutionFiles} agent_wrote=${e.agentWrote} selfchecks=${e.selfchecks}${e.idleSec !== undefined ? ` idle_min=${Math.round(e.idleSec / 60)}` : ''}`)
  }
  if (inFlight.length > 12) lines.push(`  … ${inFlight.length - 12} more`)
  lines.push(`next ${next.length} to dispatch (${candidates.length} left; [staged] = workdir prepped; dead = transport/429 deaths):`)
  for (const n of next) lines.push(`  ${n.task} [${n.state}]`)
  lines.push(`FAIL awaiting round 2 (a2, feedback.md ready): ${awaitingRound2}`)
  lines.push('collect (mutating) stays in the repo: tools/agentbench/sdl5-status.sh collect')

  return {
    present: true,
    tasksTotal: tasks.length,
    tasksWithVerdict: verdictTasks.size,
    pass,
    fail,
    validityFail: validity,
    leak,
    ratelimit: rate,
    transportFail: transport,
    stall,
    inFlight: inFlight.length,
    oldestInFlightIdleSec: oldestIdleSec > 0 ? oldestIdleSec : undefined,
    failAwaitingRound2: awaitingRound2,
    nextRemaining: candidates.length,
    next,
    text: lines.join('\n'),
  }
}

const sdl5Tool = {
  name: 'eda_sdl5_status',
  host: 'independent',
  description:
    'Read-only snapshot of the SDL5 agent-benchmark sweep state in `_builds/sdl5/` (ledger.tsv + waves.tsv + attempt workdirs): PASS/FAIL verdict aggregate by class, 429/transport/stall death counts split into quota vs concurrent, in-flight attempts with per-attempt file activity and idle time (the reliable death signal — the harness may report an agent death much later), the next tasks to dispatch with staged/dead annotations, and FAIL tasks whose round-2 feedback is ready. Mirrors the status mode of `tools/agentbench/sdl5-status.sh`; collecting a DONE workdir (verification, verdict rows) stays in that repo script and is not done here.',
  parameters: {
    type: 'object',
    additionalProperties: false,
    properties: {
      repo: { type: 'string', description: 'Repository root. Defaults to the eda-cad-builder checkout; only set it when inspecting another tree.' },
      nextN: { type: 'integer', description: 'How many next-to-dispatch tasks to list, 0-10. Default 3.' },
    },
  },
  isConcurrencySafe: () => true,
  timeoutMs: 30_000,
  output: {
    schema: {
      type: 'object',
      additionalProperties: false,
      required: ['present', 'text'],
      properties: {
        present: { type: 'boolean' },
        tasksTotal: { type: 'integer' },
        tasksWithVerdict: { type: 'integer' },
        pass: { type: 'integer' },
        fail: { type: 'integer' },
        validityFail: { type: 'integer' },
        leak: { type: 'integer' },
        ratelimit: { type: 'integer' },
        transportFail: { type: 'integer' },
        stall: { type: 'integer' },
        inFlight: { type: 'integer' },
        oldestInFlightIdleSec: { type: 'integer' },
        failAwaitingRound2: { type: 'integer' },
        nextRemaining: { type: 'integer' },
        next: {
          type: 'array',
          items: {
            type: 'object',
            additionalProperties: false,
            required: ['task', 'state'],
            properties: { task: { type: 'string' }, state: { type: 'string' } },
          },
        },
        text: { type: 'string' },
      },
    },
    render: (_args, value) => [{ type: 'text', text: value.text }],
  },
  async execute(args) {
    const repo = typeof args?.repo === 'string' && args.repo !== '' ? args.repo : DEFAULT_REPO
    const nextN = Math.min(10, Math.max(0, Number.isFinite(args?.nextN) ? Math.trunc(args.nextN) : 3))
    const value = await sdl5Status(repo, nextN)
    const { text, present, ...rest } = value
    return present ? { present, text, ...rest } : { present, text }
  },
}

export const inject = ['tools']

export function apply(ctx) {
  const disposers = [
    ctx.tools.register(statusTool),
    ctx.tools.register(logTool),
    ctx.tools.register(waitTool),
    ctx.tools.register(sdl5Tool),
  ]
  return ctx.effect(() => () => {
    for (const dispose of disposers) dispose()
  })
}
