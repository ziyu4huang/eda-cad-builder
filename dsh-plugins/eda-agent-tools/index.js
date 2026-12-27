/**
 * eda-agent-tools — DSH Host plugin that exposes the eda-cad-builder long-run
 * operating experience as agent tools.
 *
 * Long-run monitoring (read-only; they never start, stop, or write anything):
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
 *
 * SDL5 self-develop loop (`_builds/sdl5/`):
 * - `eda_sdl5_status`      Read-only sweep snapshot: verdict aggregate, deaths
 *                          split quota/concurrent, in-flight vs staged, DONE-
 *                          but-uncollected workdirs, a2 round tally, quota-stop
 *                          gate, next tasks per round.
 * - `eda_sdl5_wave_stats`  Read-only per-wave tally behind the report table.
 * - `eda_sdl5_collect`     Runs `tools/agentbench/agent-collect.sh` (hidden-test
 *                          verification + leak audit + feedback + ledger row).
 * - `eda_sdl5_dispatch_log` Runs `tools/agentbench/sdl5-dispatch-log.sh` before
 *                          a dispatch; refuses double dispatch and a third same-model
 *                          attempt after two max-tokens deaths (SDL8 escalation gate).
 * - `eda_sdl5_triage`      SDL8 death triage (`tools/agentbench/sdl5-triage.sh`):
 *                          classifies recent subagent endings, writes death rows for
 *                          in-flight attempts, collects landed files, suggests routes.
 * - `eda_sdl5_stage`       Runs `tools/agentbench/agent-prep.sh` for the next a1
 *                          or a2 candidates; never wipes live agent work.
 *
 * The mutating tools are thin invocations of the tracked repo runner scripts:
 * the scripts remain the single source of truth for verification, audit, BRIEF
 * text and the ledger format. Every tool result is a lossless-JSON value
 * (no `undefined`-valued properties): the Harness rejects anything else.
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
// SDL5 agent sweep (`_builds/sdl5/`)
//
// Read-only:  eda_sdl5_status, eda_sdl5_wave_stats — JS mirrors of the status
//             mode of tools/agentbench/sdl5-status.sh and of the per-wave tally.
// Mutating:   eda_sdl5_collect / eda_sdl5_dispatch_log / eda_sdl5_stage — thin
//             invocations of the tracked repo runner scripts (agent-collect.sh,
//             sdl5-dispatch-log.sh, agent-prep.sh). The scripts stay the single
//             source of truth for verification, leak audit, BRIEF text and the
//             ledger row format; the tools replace the hand-rolled
//             `collect …; sdl5-status.sh | awk …; dispatch-log …; prep …`
//             bash pipelines and build in the guards those pipelines relied on.
// ---------------------------------------------------------------------------

const SDL5_DIR = '_builds/sdl5'
const TERMINAL_DEATH = new Set(['ratelimit', 'transport-fail'])
const SHORT_PREFIX = /^cvdp_copilot_/
const MAX_TASKS_PER_CALL = 20

function isTerminalStatus(status) {
  return /^\d+$/.test(String(status ?? '')) || TERMINAL_DEATH.has(status)
}

/**
 * An attempt is open while its LATEST ledger row is a dispatch/stall row or
 * absent. The last row decides, not "any terminal row": a task re-dispatched
 * after a 429/transport death carries that old row forever (2026-12-23 pitfall).
 */
function isOpenStatus(status) {
  return status === '' || status === 'redispatch' || status === 'stall'
}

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

/** Last ledger row for one task/attempt (null when absent). Columns: task, attempt, status, verdict, class, leak, done, secs, note. */
function lastRowFor(rows, task, attempt) {
  let last = null
  for (const r of rows) {
    if (r[0] === task && r[1] === attempt) last = r
  }
  return last
}

async function readSdl5(repo) {
  const dir = join(repo, SDL5_DIR)
  const ledgerText = await readText(join(dir, 'ledger.tsv'))
  const tasksText = await readText(join(dir, 'tasks.txt'))
  if (ledgerText === null || tasksText === null) return null
  return {
    dir,
    ledger: parseTSV(ledgerText),
    tasks: tasksText.split('\n').filter(Boolean),
    waves: parseTSV(await readText(join(dir, 'waves.tsv'))),
  }
}

/** Repo-relative taskpack dir containing `<task>/task.yaml`, or null. */
async function packDirFor(repo, task) {
  const root = join(repo, 'tools', 'agentbench', 'taskpack')
  let families = []
  try {
    families = (await readdir(root, { withFileTypes: true })).filter(e => e.isDirectory()).map(e => e.name).sort()
  } catch {
    return null
  }
  for (const f of families) {
    const rel = `tools/agentbench/taskpack/${f}/${task}`
    if (await existsP(join(repo, rel, 'task.yaml'))) return rel
  }
  return null
}

/**
 * What an agent left in a workdir: DONE marker, BRIEF presence, and files
 * newer than BRIEF.md outside public/ and prev/ (the sdl5-status.sh rule).
 */
async function workdirState(workdir) {
  const briefMs = await mtimeMsOf(join(workdir, 'BRIEF.md'))
  const files = await walkFiles(workdir, new Set(['public', 'prev', 'BRIEF.md']))
  let agentFiles = 0
  let newestWriteMs = 0
  for (const f of files) {
    const m = await mtimeMsOf(f)
    if (m === null) continue
    if (briefMs !== null && m > briefMs) agentFiles++
    if (m > newestWriteMs) newestWriteMs = m
  }
  return {
    brief: briefMs !== null,
    briefMs,
    done: await existsP(join(workdir, 'DONE')),
    agentFiles,
    newestWriteMs,
    solutionFiles: (await walkFiles(join(workdir, 'solution'))).length,
    selfchecks: await lineCount(join(workdir, 'selfcheck.jsonl')),
  }
}

/** Latest dispatch time per task from waves.tsv. */
function latestDispatchMs(waves) {
  const waveMaxMs = new Map()
  for (const w of waves) {
    const ms = waveTimeToMs(w[1])
    if (ms !== null && w[2] !== undefined) {
      const cur = waveMaxMs.get(w[2])
      if (cur === undefined || ms > cur) waveMaxMs.set(w[2], ms)
    }
  }
  return task => waveMaxMs.get(task) ?? null
}

/** a1 candidates: no PASS/FAIL row and the last a1 row is not a dispatch/stall row. */
function nextA1(s) {
  const passT = new Set(), failT = new Set(), lastA1 = new Map()
  for (const r of s.ledger) {
    if (r[3] === 'PASS') passT.add(r[0])
    if (r[3] === 'FAIL') failT.add(r[0])
    if (r[1] === 'a1') lastA1.set(r[0], r[2] ?? '')
  }
  return s.tasks.filter(t => !passT.has(t) && !failT.has(t) && lastA1.get(t) !== 'redispatch' && lastA1.get(t) !== 'stall')
}

/** a1 FAIL tasks with a feedback.md (the a2 pool), in ledger order. */
async function a1FailWithFeedback(s) {
  const out = []
  for (const r of s.ledger) {
    if (r[1] !== 'a1' || r[3] !== 'FAIL' || out.includes(r[0])) continue
    if (await existsP(join(s.dir, r[0], 'a1', 'feedback.md'))) out.push(r[0])
  }
  return out
}

/** a2 candidates: tasks from the a2 pool without any a2 ledger row (tasks.txt order). */
async function nextA2(s) {
  const pool = await a1FailWithFeedback(s)
  return s.tasks.filter(t => pool.includes(t) && !s.ledger.some(r => r[0] === t && r[1] === 'a2'))
}

/**
 * Quota-stop gate: the protocol after a QUOTA/429 stop is "wait >= 3h, then a
 * single probe". The ledger has no timestamp column, so the stop time is read
 * from the `HH:MM` the stop notes carry; absent timestamps are reported as
 * unknown rather than guessed.
 */
function quotaGate(ledger, nowMs, waitMin) {
  let last = null
  let killed = 0
  for (const r of ledger) {
    if (r[2] !== 'ratelimit' || !String(r[8] ?? '').includes('QUOTA')) continue
    killed++
    const m = /(\d{1,2}):(\d{2})/.exec(String(r[8]))
    if (m !== null) last = { hour: Number(m[1]), minute: Number(m[2]), at: `${m[1]}:${m[2]}` }
  }
  if (last === null) return { known: false, killed }
  const d = new Date(nowMs)
  let at = new Date(d.getFullYear(), d.getMonth(), d.getDate(), last.hour, last.minute).getTime()
  if (at > nowMs + 3600_000) at -= 86400_000
  const sinceMin = Math.max(0, Math.round((nowMs - at) / 60_000))
  return { known: true, killed, at: last.at, sinceMin, waitMin, probeAllowed: sinceMin >= waitMin }
}

function fmtDuration(min) {
  if (min < 60) return `${min}m`
  return min % 60 === 0 ? `${Math.floor(min / 60)}h` : `${Math.floor(min / 60)}h${min % 60}m`
}

function nextItemSchema() {
  return {
    type: 'array',
    items: {
      type: 'object',
      additionalProperties: false,
      required: ['task', 'state'],
      properties: { task: { type: 'string' }, state: { type: 'string' } },
    },
  }
}

/** Attempt dirs of every task (sorted), as `{task, attempt}`. */
async function attemptDirs(s) {
  const out = []
  let topEntries = []
  try {
    topEntries = (await readdir(s.dir, { withFileTypes: true })).filter(e => e.isDirectory()).map(e => e.name).sort()
  } catch {
    topEntries = []
  }
  for (const t of topEntries) {
    let atts = []
    try {
      atts = (await readdir(join(s.dir, t), { withFileTypes: true })).filter(e => e.isDirectory() && /^a\d/.test(e.name)).map(e => e.name).sort()
    } catch {
      continue
    }
    for (const a of atts) out.push({ task: t, attempt: a })
  }
  return out
}

async function sdl5Status(repo, nextN, quotaWaitMin) {
  const s = await readSdl5(repo)
  if (s === null) {
    return { present: false, text: `no SDL5 sweep state (${join(repo, SDL5_DIR)}/ledger.tsv or tasks.txt missing)` }
  }
  const { ledger, tasks, waves } = s
  const now = Date.now()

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

  const dispatchMs = latestDispatchMs(waves)
  const dispatchedAfter = (task, briefMs) =>
    briefMs !== null && dispatchMs(task) !== null && dispatchMs(task) >= briefMs - 90_000

  // In-flight (no DONE, open last row) and ready to collect (DONE, open last row).
  const dispatched = []
  const staged = []
  const ready = []
  for (const { task: t, attempt: a } of await attemptDirs(s)) {
    const lastStatus = lastRowFor(ledger, t, a)?.[2] ?? ''
    const open = isOpenStatus(lastStatus)
    const wd = join(s.dir, t, a)
    if (await existsP(join(wd, 'DONE'))) {
      if (open) ready.push({ task: t, attempt: a })
      continue
    }
    if (!open) continue
    const w = await workdirState(wd)
    const entry = {
      task: t,
      attempt: a,
      solutionFiles: w.solutionFiles,
      agentWrote: w.agentFiles,
      selfchecks: w.selfchecks,
      ...(w.newestWriteMs > 0 ? { idleSec: Math.max(0, Math.round((now - w.newestWriteMs) / 1000)) } : {}),
    }
    if (dispatchedAfter(t, w.briefMs)) dispatched.push(entry)
    else staged.push(entry)
  }
  const inFlight = [...dispatched, ...staged]

  // Next a1 candidates with staged/dead annotation.
  const candidates = nextA1(s)
  const next = []
  for (const t of candidates.slice(0, nextN)) {
    const briefMs = await mtimeMsOf(join(s.dir, t, 'a1', 'BRIEF.md'))
    const dead = ledger.filter(r => r[0] === t && TERMINAL_DEATH.has(r[2])).length
    next.push({ task: t, state: briefMs !== null && !dispatchedAfter(t, briefMs) ? 'staged' : `dead=${dead}` })
  }

  // a2 feedback round.
  const pool = await a1FailWithFeedback(s)
  let a2Awaiting = 0
  let a2Flipped = 0
  let a2StillFail = 0
  let a2InFlight = 0
  for (const t of pool) {
    const last = lastRowFor(ledger, t, 'a2')
    const status = last?.[2] ?? ''
    if (last?.[3] === 'PASS') a2Flipped++
    else if (last?.[3] === 'FAIL') a2StillFail++
    else if (status === 'redispatch' || status === 'stall') a2InFlight++
    else a2Awaiting++
  }
  const a2Next = []
  for (const t of (await nextA2(s)).slice(0, nextN)) {
    const w = await workdirState(join(s.dir, t, 'a2'))
    a2Next.push({ task: t, state: w.brief && w.agentFiles === 0 && !w.done ? 'staged' : 'feedback-ready' })
  }

  const gate = quotaGate(ledger, now, quotaWaitMin)
  const oldestDispatchedIdle = dispatched.reduce((max, e) => (e.idleSec !== undefined && e.idleSec > max ? e.idleSec : max), 0)
  const verdictTasks = new Set(ledger.filter(r => r[3] === 'PASS' || r[3] === 'FAIL').map(r => r[0]))

  const lines = []
  lines.push(`SDL5 sweep: ${tasks.length} tasks, ledger ${ledger.length} rows, waves ${waves.length} dispatches`)
  lines.push(`verdicts: PASS ${pass} | FAIL ${fail} (validity ${validity} / compile-error ${compileErr} / tb-fail ${tbFail} / timeout ${timeoutN} / harness-error ${harnessErr}) | LEAK ${leak}`)
  lines.push(`deaths: ratelimit ${rate} (quota ${quota} / concurrent ${rate - quota}) | stall ${stall} | transport-fail ${transport}`)
  lines.push(`tasks with a collected verdict: ${verdictTasks.size} / ${tasks.length}`)
  lines.push(`in-flight: ${dispatched.length} dispatched${oldestDispatchedIdle > 0 ? ` (oldest write ${fmtDuration(Math.round(oldestDispatchedIdle / 60))} ago${oldestDispatchedIdle > 2700 ? ' — SUSPECT, agent may have died; the harness reports late' : ''})` : ''}, ${staged.length} staged only`)
  for (const e of inFlight.slice(0, 12)) {
    lines.push(`  ${e.task}/${e.attempt} ${dispatched.includes(e) ? 'dispatched' : 'staged'} solution_files=${e.solutionFiles} agent_wrote=${e.agentWrote} selfchecks=${e.selfchecks}${e.idleSec !== undefined ? ` idle_min=${Math.round(e.idleSec / 60)}` : ''}`)
  }
  if (inFlight.length > 12) lines.push(`  … ${inFlight.length - 12} more`)
  lines.push(`ready to collect (DONE, no verdict row): ${ready.length}${ready.length === 0 ? '' : ' → eda_sdl5_collect'}`)
  for (const r of ready.slice(0, 12)) lines.push(`  ${r.task}/${r.attempt}`)
  lines.push(`a2 feedback round: flipped (a1 FAIL → a2 PASS) ${a2Flipped} | still FAIL ${a2StillFail} | in flight ${a2InFlight} | awaiting dispatch ${a2Awaiting}`)
  if (a2Next.length > 0) {
    lines.push(`next a2 to stage/dispatch:`)
    for (const n of a2Next) lines.push(`  ${n.task} [${n.state}]`)
  }
  lines.push(`next a1 to dispatch (${candidates.length} left; [staged] = workdir prepped; dead = transport/429 deaths):`)
  for (const n of next) lines.push(`  ${n.task} [${n.state}]`)
  lines.push(gate.known
    ? `quota: ${gate.killed} agent row(s) killed by QUOTA, last stop noted at ${gate.at} → ${fmtDuration(gate.sinceMin)} ago; ${gate.probeAllowed ? `probe allowed (>= ${fmtDuration(gate.waitMin)} waited)` : `WAIT — probe no earlier than ${fmtDuration(gate.waitMin)} after the stop (${fmtDuration(gate.waitMin - gate.sinceMin)} left)`}`
    : `quota: ${gate.killed} QUOTA-killed row(s) carry no HH:MM — time the 3h wait from the stop you observed`)
  lines.push('loop: eda_sdl5_collect → eda_sdl5_dispatch_log (refuses a 3rd same-model attempt after 2 max-tokens deaths unless escalated) → eda_sdl5_stage; on a SUSPECT in-flight or a death report run eda_sdl5_triage (repo runner scripts underneath; do not hand-roll awk over sdl5-status.sh)')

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
    dispatched: dispatched.length,
    staged: staged.length,
    ...(oldestDispatchedIdle > 0 ? { oldestDispatchedIdleSec: oldestDispatchedIdle } : {}),
    readyToCollect: ready.length,
    a2: { flipped: a2Flipped, stillFail: a2StillFail, inFlight: a2InFlight, awaitingDispatch: a2Awaiting, next: a2Next },
    quota: { killed: gate.killed, known: gate.known, ...(gate.known ? { sinceMin: gate.sinceMin, probeAllowed: gate.probeAllowed } : {}) },
    nextRemaining: candidates.length,
    next,
    text: lines.join('\n'),
  }
}

const sdl5Tool = {
  name: 'eda_sdl5_status',
  host: 'independent',
  description:
    'Snapshot of the SDL5 agent-benchmark sweep state in `_builds/sdl5/` (ledger.tsv + waves.tsv + attempt workdirs): PASS/FAIL aggregate by class, 429 deaths split into quota vs concurrent, in-flight attempts with file activity and idle time (the reliable death signal), workdirs that are DONE but not yet collected, the a2 feedback-round tally (flipped / still FAIL / awaiting dispatch), the next tasks to stage or dispatch, and whether the post-quota-stop wait has elapsed. Read-only; collecting, staging and dispatch logging are the eda_sdl5_collect / eda_sdl5_stage / eda_sdl5_dispatch_log tools.',
  parameters: {
    type: 'object',
    additionalProperties: false,
    properties: {
      repo: { type: 'string', description: 'Repository root. Defaults to the eda-cad-builder checkout; only set it when inspecting another tree.' },
      nextN: { type: 'integer', description: 'How many next-to-dispatch tasks to list per round, 0-10. Default 3.' },
      quotaWaitMin: { type: 'integer', description: 'Minutes that must pass after a QUOTA stop before a probe dispatch is allowed. Default 180 (the 3h protocol).' },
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
        dispatched: { type: 'integer' },
        staged: { type: 'integer' },
        oldestDispatchedIdleSec: { type: 'integer' },
        readyToCollect: { type: 'integer' },
        a2: {
          type: 'object',
          additionalProperties: false,
          required: ['flipped', 'stillFail', 'inFlight', 'awaitingDispatch', 'next'],
          properties: {
            flipped: { type: 'integer' },
            stillFail: { type: 'integer' },
            inFlight: { type: 'integer' },
            awaitingDispatch: { type: 'integer' },
            next: nextItemSchema(),
          },
        },
        quota: {
          type: 'object',
          additionalProperties: false,
          required: ['killed', 'known'],
          properties: {
            killed: { type: 'integer' },
            known: { type: 'boolean' },
            sinceMin: { type: 'integer' },
            probeAllowed: { type: 'boolean' },
          },
        },
        nextRemaining: { type: 'integer' },
        next: nextItemSchema(),
        text: { type: 'string' },
      },
    },
    render: (_args, value) => [{ type: 'text', text: value.text }],
  },
  async execute(args) {
    const repo = typeof args?.repo === 'string' && args.repo !== '' ? args.repo : DEFAULT_REPO
    const nextN = Math.min(10, Math.max(0, Number.isFinite(args?.nextN) ? Math.trunc(args.nextN) : 3))
    const quotaWaitMin = Math.min(1440, Math.max(1, Number.isFinite(args?.quotaWaitMin) ? Math.trunc(args.quotaWaitMin) : 180))
    const value = await sdl5Status(repo, nextN, quotaWaitMin)
    const { text, present, ...rest } = value
    return present ? { present, text, ...rest } : { present, text }
  },
}

// ---- mutating tools: thin invocations of the repo runner scripts ----------

/** Run one command from the repo root; abort kills the child. */
function run(repo, cmd, args, { env = {}, signal, timeoutMs = 60_000 } = {}) {
  return new Promise(resolve => {
    const child = execFile(cmd, args, {
      cwd: repo,
      maxBuffer: 8 * 1024 * 1024,
      timeout: timeoutMs,
      env: { ...process.env, ...env },
    }, (err, stdout, stderr) => {
      const code = err ? (typeof err.code === 'number' ? err.code : 1) : 0
      if (signal) signal.removeEventListener('abort', onAbort)
      resolve({ code, stdout: String(stdout ?? ''), stderr: String(stderr ?? ''), killed: signal?.aborted === true })
    })
    const onAbort = () => child.kill('SIGTERM')
    if (signal) {
      if (signal.aborted) child.kill('SIGTERM')
      else signal.addEventListener('abort', onAbort, { once: true })
    }
  })
}

const runScript = (repo, script, args, opts) => run(repo, 'bash', [script, ...args], opts)

function lastLine(text) {
  return clip((String(text ?? '').split('\n').map(l => l.trim()).filter(Boolean).pop() ?? ''), 160)
}

function plainNames(values) {
  return values.every(v => /^[A-Za-z0-9_]+$/.test(v))
}

/** Repo-overrun check (port of the tail of `sdl5-status.sh collect`). */
async function repoOverrun(repo) {
  const wip = await readText(join(repo, SDL5_DIR, 'user-wip.txt'))
  const runner = /tools\/agentbench\/(agent-prep|agent-collect|sdl5-status|sdl5-reverify|sdl5-dispatch-log)\.sh/
  const builtin = [/^ M AGENTS\.md$/, /^\?\? docs\/benchmark-collect-plan\.md$/]
  const user = (wip ?? '').split('\n').map(l => l.replace(/\s+$/, '')).filter(l => l !== '' && !l.startsWith('#'))
    .map(p => { try { return new RegExp(p) } catch { return null } })
    .filter(r => r !== null)
  const res = await run(repo, 'git', ['status', '--short'], { timeoutMs: 15_000 })
  const stray = res.stdout.split('\n').filter(Boolean)
    .filter(l => !runner.test(l))
    .filter(l => !builtin.some(p => p.test(l)) && !user.some(p => p.test(l)))
  return { stray: stray.length, lines: stray.slice(0, 10).map(l => clip(l, 120)) }
}

const collectTool = {
  name: 'eda_sdl5_collect',
  host: 'independent',
  description:
    'Collect finished SDL5 attempts by running the repo verifier (`tools/agentbench/agent-collect.sh`): hidden-test verification, strict leak audit, a feedback.md pack on FAIL and the ledger verdict row — the agent report is never the verdict. With `task` it collects that one attempt; without it, it collects up to `maxTasks` workdirs that hold a DONE marker but no verdict row (what `eda_sdl5_status` lists as ready). Ends with the repo-overrun check (stray edits outside the runner scripts and the user-wip whitelist). Refuses to collect an attempt that is still running, was already collected, or died on 429/transport.',
  parameters: {
    type: 'object',
    additionalProperties: false,
    properties: {
      task: { type: 'string', description: 'Taskpack name (e.g. cvdp_copilot_sorter_0001). Omit to sweep every ready workdir.' },
      attempt: { type: 'string', description: 'Attempt label, default a1; set a2 for the feedback round. Only used with `task`.' },
      maxTasks: { type: 'integer', description: 'Sweep only: collect at most this many ready workdirs per call, 1-10. Default 4 (each verification can take minutes).' },
      repo: { type: 'string', description: 'Repository root. Defaults to the eda-cad-builder checkout.' },
    },
  },
  isConcurrencySafe: () => false,
  timeoutMs: 900_000,
  output: {
    schema: {
      type: 'object',
      additionalProperties: false,
      required: ['collected', 'text'],
      properties: {
        collected: { type: 'integer' },
        pass: { type: 'integer' },
        fail: { type: 'integer' },
        rows: {
          type: 'array',
          items: {
            type: 'object',
            additionalProperties: false,
            required: ['task', 'attempt'],
            properties: {
              task: { type: 'string' },
              attempt: { type: 'string' },
              verdict: { type: 'string' },
              class: { type: 'string' },
              leak: { type: 'string' },
              files: { type: 'integer' },
              feedback: { type: 'boolean' },
              skipped: { type: 'string' },
              error: { type: 'string' },
            },
          },
        },
        repoStray: { type: 'integer' },
        aborted: { type: 'boolean' },
        text: { type: 'string' },
      },
    },
    render: (_args, value) => [{ type: 'text', text: value.text }],
  },
  async execute(args, exec) {
    const repo = typeof args?.repo === 'string' && args.repo !== '' ? args.repo : DEFAULT_REPO
    const signal = exec?.signal
    const s = await readSdl5(repo)
    if (s === null) throw new Error(`eda_sdl5_collect: no SDL5 sweep state under ${join(repo, SDL5_DIR)}`)

    let targets = []
    if (typeof args?.task === 'string' && args.task !== '') {
      const attempt = typeof args?.attempt === 'string' && args.attempt !== '' ? args.attempt : 'a1'
      if (!plainNames([args.task]) || !/^[a-z0-9]+$/.test(attempt)) {
        throw new Error('eda_sdl5_collect: `task` and `attempt` must be plain names')
      }
      targets = [{ task: args.task, attempt }]
    } else {
      const maxTasks = Math.min(10, Math.max(1, Number.isFinite(args?.maxTasks) ? Math.trunc(args.maxTasks) : 4))
      for (const { task, attempt } of await attemptDirs(s)) {
        if (targets.length >= maxTasks) break
        if (!(await existsP(join(s.dir, task, attempt, 'DONE')))) continue
        if (!isOpenStatus(lastRowFor(s.ledger, task, attempt)?.[2] ?? '')) continue
        targets.push({ task, attempt })
      }
    }

    const rows = []
    let aborted = false
    for (const { task, attempt } of targets) {
      if (signal?.aborted) { aborted = true; break }
      const wd = join(SDL5_DIR, task, attempt)
      const last = lastRowFor(s.ledger, task, attempt)
      const lastStatus = last?.[2] ?? ''
      if (last?.[3] === 'PASS' || last?.[3] === 'FAIL') {
        rows.push({ task, attempt, skipped: `already collected (${last[3]})` })
        continue
      }
      if (TERMINAL_DEATH.has(lastStatus)) {
        rows.push({ task, attempt, skipped: `attempt died (${lastStatus}) — re-stage and redispatch instead` })
        continue
      }
      if (!(await existsP(join(repo, wd, 'DONE')))) {
        rows.push({
          task,
          attempt,
          skipped: lastStatus === 'redispatch' || lastStatus === 'stall'
            ? 'no DONE yet — agent still running (collect only after DONE)'
            : 'no DONE in workdir',
        })
        continue
      }
      const pack = await packDirFor(repo, task)
      if (pack === null) {
        rows.push({ task, attempt, error: 'no taskpack found under tools/agentbench/taskpack/*/' })
        continue
      }
      const res = await runScript(repo, 'tools/agentbench/agent-collect.sh', [pack, wd, 'sdl5', join(SDL5_DIR, 'ledger.tsv'), attempt], { signal, timeoutMs: 600_000 })
      if (res.killed && signal?.aborted) {
        aborted = true
        rows.push({ task, attempt, error: 'collect aborted mid-verification — the ledger row was not written; collect again' })
        break
      }
      const m = /^(\S+) (\S+): verify_rc=(\d+) verdict=(\S+) class=(\S+) leak=(\S+) done=(\S+) files=(\d+)$/.exec(lastLine(res.stdout))
      if (m !== null) {
        rows.push({
          task,
          attempt,
          verdict: m[4],
          class: m[5],
          leak: m[6],
          files: Number(m[8]),
          feedback: m[4] === 'FAIL' ? await existsP(join(repo, wd, 'feedback.md')) : false,
        })
      } else {
        rows.push({ task, attempt, error: `agent-collect exit ${res.code}: ${lastLine(res.stderr || res.stdout)}` })
      }
    }

    const collected = rows.filter(r => r.verdict !== undefined)
    const overrun = aborted ? { stray: 0, lines: [] } : await repoOverrun(repo)
    const lines = []
    lines.push(collected.length === 0
      ? `collected: none (${targets.length === 0 ? 'no workdir is DONE without a verdict row' : 'see rows'})`
      : `collected ${collected.length}: ${collected.map(r => `${r.task.replace(SHORT_PREFIX, '')}/${r.attempt}=${r.verdict}${r.verdict === 'FAIL' ? `(${r.class})` : ''}${r.leak === 'LEAK' ? ' LEAK' : ''}`).join(', ')}`)
    for (const r of rows) {
      if (r.skipped !== undefined) lines.push(`  skipped ${r.task}/${r.attempt}: ${r.skipped}`)
      else if (r.error !== undefined) lines.push(`  error   ${r.task}/${r.attempt}: ${r.error}`)
      else if (r.feedback) lines.push(`  feedback: ${SDL5_DIR}/${r.task}/${r.attempt}/feedback.md`)
    }
    if (aborted) lines.push('repo overrun check skipped (aborted)')
    else if (overrun.stray === 0) lines.push('repo: clean (no agent edits outside the runner scripts and the user-wip whitelist)')
    else {
      lines.push(`repo: ${overrun.stray} unexpected change(s) — check for agent overrun:`)
      for (const l of overrun.lines) lines.push(`  ${l}`)
    }
    lines.push('next: eda_sdl5_dispatch_log for the task you are about to dispatch, then eda_sdl5_stage to back-fill')
    return {
      collected: collected.length,
      pass: collected.filter(r => r.verdict === 'PASS').length,
      fail: collected.filter(r => r.verdict === 'FAIL').length,
      rows,
      repoStray: overrun.stray,
      aborted,
      text: lines.join('\n'),
    }
  },
}

const dispatchLogTool = {
  name: 'eda_sdl5_dispatch_log',
  host: 'independent',
  description:
    'Record SDL5 dispatches in the ledger (`tools/agentbench/sdl5-dispatch-log.sh`): one waves.tsv row per task and a non-terminal `redispatch` ledger row, which is what makes an attempt show as in-flight. Call it right before each `subagent` dispatch. Refuses a task that is not in tasks.txt, whose workdir has no BRIEF.md (stage it first), or whose latest ledger row is already a dispatch/stall row (double dispatch). Up to 20 tasks per call.',
  parameters: {
    type: 'object',
    additionalProperties: false,
    required: ['tasks'],
    properties: {
      tasks: {
        type: 'array',
        items: { type: 'string', description: 'Taskpack name, e.g. cvdp_copilot_sorter_0001.' },
        description: 'Taskpacks about to be dispatched (1-20).',
      },
      attempt: { type: 'string', description: 'Attempt label written to the ledger: a1 for the first sweep, a2 for the feedback round. Default a1.' },
      wave: { type: 'string', description: 'Wave label for waves.tsv (e.g. w19). Omit to continue the latest wave in the file.' },
      escalated: { type: 'boolean', description: 'Set true only when this dispatch uses a stronger model than the one that died: the ledger gate (SDL8) refuses a task with two or more max-tokens death rows otherwise.' },
      repo: { type: 'string', description: 'Repository root. Defaults to the eda-cad-builder checkout.' },
    },
  },
  isConcurrencySafe: () => false,
  timeoutMs: 60_000,
  output: {
    schema: {
      type: 'object',
      additionalProperties: false,
      required: ['logged', 'text'],
      properties: {
        logged: { type: 'integer' },
        refused: { type: 'integer' },
        text: { type: 'string' },
      },
    },
    render: (_args, value) => [{ type: 'text', text: value.text }],
  },
  async execute(args) {
    const tasks = Array.isArray(args?.tasks) ? [...new Set(args.tasks.filter(t => typeof t === 'string' && t !== ''))] : []
    if (tasks.length === 0 || tasks.length > MAX_TASKS_PER_CALL) {
      throw new Error(`eda_sdl5_dispatch_log: \`tasks\` must name 1-${MAX_TASKS_PER_CALL} taskpacks`)
    }
    const attempt = typeof args?.attempt === 'string' && args.attempt !== '' ? args.attempt : 'a1'
    const wave = typeof args?.wave === 'string' && args.wave !== '' ? args.wave : undefined
    const escalated = args?.escalated === true
    if (!plainNames(tasks) || !/^[a-z0-9]+$/.test(attempt) || (wave !== undefined && !/^[A-Za-z0-9_-]+$/.test(wave))) {
      throw new Error('eda_sdl5_dispatch_log: task, attempt and wave must be plain names')
    }
    const repo = typeof args?.repo === 'string' && args.repo !== '' ? args.repo : DEFAULT_REPO
    const s = await readSdl5(repo)
    if (s === null) throw new Error(`eda_sdl5_dispatch_log: no SDL5 sweep state under ${join(repo, SDL5_DIR)}`)

    const logged = []
    const refused = []
    for (const t of tasks) {
      if (!s.tasks.includes(t)) { refused.push({ task: t, reason: 'not in tasks.txt' }); continue }
      const last = lastRowFor(s.ledger, t, attempt)
      const status = last?.[2] ?? ''
      if (status === 'redispatch' || status === 'stall') { refused.push({ task: t, reason: `already in flight (latest ${attempt} row is ${status})` }); continue }
      if (last?.[3] === 'PASS' || last?.[3] === 'FAIL') { refused.push({ task: t, reason: `already collected (${last[3]})` }); continue }
      if (!(await existsP(join(repo, SDL5_DIR, t, attempt, 'BRIEF.md')))) { refused.push({ task: t, reason: `workdir has no BRIEF.md — eda_sdl5_stage first` }); continue }
      const env = { ...(wave !== undefined ? { WAVE: wave } : {}), ...(escalated ? { ESCALATED: '1' } : {}) }
      const res = await runScript(repo, 'tools/agentbench/sdl5-dispatch-log.sh', [t, attempt], { env, timeoutMs: 15_000 })
      if (res.code === 0) logged.push({ task: t, line: clip(lastLine(res.stdout), 120) })
      else if (res.code === 3) refused.push({ task: t, reason: `SDL8 escalation gate — ${clip(lastLine(res.stderr || res.stdout), 400)}` })
      else refused.push({ task: t, reason: `dispatch-log exit ${res.code}: ${lastLine(res.stderr || res.stdout)}` })
    }
    const lines = []
    lines.push(`logged ${logged.length} dispatch row(s)${wave !== undefined ? ` (wave ${wave})` : ''}`)
    for (const l of logged) lines.push(`  ${l.task}: ${l.line}`)
    for (const r of refused) lines.push(`  REFUSED ${r.task}: ${r.reason}`)
    if (logged.length > 0) lines.push('dispatch now; if an agent dies, run eda_sdl5_triage (it classifies the death from the session log, writes the ledger row, collects landed files and suggests the next route)')
    return { logged: logged.length, refused: refused.length, text: lines.join('\n') }
  },
}

const triageTool = {
  name: 'eda_sdl5_triage',
  host: 'independent',
  description:
    'SDL8 death triage (`tools/agentbench/sdl5-triage.sh`): scans recent DSH subagent session logs, classifies each ending — max-tokens as reasoning-spiral / text-loop / output-cap / context-overflow, HTTP 429 as quota (ratelimit row), other errors as transport-fail, no turn/end as in-flight or stalled (stall note) — maps each session to `<task>/<attempt>` from the work directory in its task message (never from the free-text label), and for attempts the ledger still shows in flight writes the death row through sdl5-ledger-row.sh, collects landed files with ALLOW_UNFIN=1 (max-tokens deaths only), and prints a tier / route suggestion (two or more max-tokens deaths on a task → T2: escalate, never the same model again; eda_sdl5_dispatch_log then refuses the task unless escalated). Read-only unless `apply` is true (exit 1 just means rows are pending); re-running is a no-op once the rows exist. Run it when eda_sdl5_status shows an in-flight attempt with a large idle time or the doctor reports max-tokens deaths.',
  parameters: {
    type: 'object',
    additionalProperties: false,
    properties: {
      apply: { type: 'boolean', description: 'Write the ledger rows and collect. Default: read-only plan.' },
      hours: { type: 'number', description: 'Only session logs modified within this many hours. Default 30.' },
      limit: { type: 'integer', description: 'Newest N session logs to inspect. Default 80.' },
      noCollect: { type: 'boolean', description: 'Do not run agent-collect.sh for max-tokens deaths that left files.' },
      task: { type: 'string', description: 'Only this taskpack, e.g. cvdp_copilot_sorter_0001.' },
      repo: { type: 'string', description: 'Repository root. Defaults to the eda-cad-builder checkout.' },
    },
  },
  isConcurrencySafe: () => false,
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
    const repo = typeof args?.repo === 'string' && args.repo !== '' ? args.repo : DEFAULT_REPO
    const argv = []
    if (args?.hours !== undefined) {
      if (!(Number.isFinite(args.hours) && args.hours > 0 && args.hours <= 24 * 14)) throw new Error('eda_sdl5_triage: `hours` must be 0 < hours <= 336')
      argv.push('--hours', String(args.hours))
    }
    if (args?.limit !== undefined) {
      if (!(Number.isInteger(args.limit) && args.limit >= 1 && args.limit <= 500)) throw new Error('eda_sdl5_triage: `limit` must be an integer 1-500')
      argv.push('--limit', String(args.limit))
    }
    if (args?.apply === true) argv.push('--apply')
    if (args?.noCollect === true) argv.push('--no-collect')
    if (typeof args?.task === 'string' && args.task !== '') {
      if (!/^[A-Za-z0-9_]+$/.test(args.task)) throw new Error('eda_sdl5_triage: `task` must be a plain name')
      argv.push('--task', args.task)
    }
    const res = await runScript(repo, 'tools/agentbench/sdl5-triage.sh', argv, { timeoutMs: 840_000 })
    const ok = res.code === 0 || (res.code === 1 && args?.apply !== true)
    const head = `sdl5-triage exit ${res.code}${res.code === 1 && args?.apply !== true ? ' (pending rows — call again with apply: true)' : ''}`
    return { ok, text: `${head}\n${clip(res.stdout, 12000)}${res.stderr ? `\n${clip(res.stderr, 2000)}` : ''}` }
  },
}

const stageTool = {
  name: 'eda_sdl5_stage',
  host: 'independent',
  description:
    'Prepare SDL5 work directories with the repo runner (`tools/agentbench/agent-prep.sh`): public-only copy, empty solution/ and the BRIEF. Without `tasks` it picks the next candidates itself — round a1: tasks with no verdict not in flight; round a2: a1 FAILs whose feedback.md exists and that have no a2 row (the previous solution is seeded into prev/ and the feedback appended to the BRIEF). Never wipes a workdir that holds agent files without a death row, a DONE marker, or a dispatch/collected ledger row; such tasks are reported under skipped. Workdirs that were only staged are re-prepped so they carry the current BRIEF.',
  parameters: {
    type: 'object',
    additionalProperties: false,
    properties: {
      round: { type: 'string', enum: ['a1', 'a2'], description: 'a1 = first sweep (default); a2 = feedback round (needs feedback.md from the a1 collect).' },
      count: { type: 'integer', description: 'How many workdirs to prepare per call when `tasks` is omitted, 1-20. Default 4.' },
      tasks: {
        type: 'array',
        items: { type: 'string', description: 'Taskpack name, e.g. cvdp_copilot_sorter_0001.' },
        description: 'Explicit taskpacks to prepare (1-20), overriding the automatic candidate pick.',
      },
      repo: { type: 'string', description: 'Repository root. Defaults to the eda-cad-builder checkout.' },
    },
  },
  isConcurrencySafe: () => false,
  timeoutMs: 120_000,
  output: {
    schema: {
      type: 'object',
      additionalProperties: false,
      required: ['staged', 'text'],
      properties: {
        staged: { type: 'integer' },
        skipped: { type: 'integer' },
        round: { type: 'string' },
        text: { type: 'string' },
      },
    },
    render: (_args, value) => [{ type: 'text', text: value.text }],
  },
  async execute(args, exec) {
    const repo = typeof args?.repo === 'string' && args.repo !== '' ? args.repo : DEFAULT_REPO
    const round = args?.round === 'a2' ? 'a2' : 'a1'
    const count = Math.min(20, Math.max(1, Number.isFinite(args?.count) ? Math.trunc(args.count) : 4))
    const explicit = Array.isArray(args?.tasks) ? [...new Set(args.tasks.filter(t => typeof t === 'string' && t !== ''))] : []
    if (explicit.length > MAX_TASKS_PER_CALL) throw new Error(`eda_sdl5_stage: \`tasks\` accepts at most ${MAX_TASKS_PER_CALL} taskpacks`)
    if (!plainNames(explicit)) throw new Error('eda_sdl5_stage: `tasks` must be plain taskpack names')
    const s = await readSdl5(repo)
    if (s === null) throw new Error(`eda_sdl5_stage: no SDL5 sweep state under ${join(repo, SDL5_DIR)}`)

    const candidates = explicit.length > 0 ? explicit : round === 'a1' ? nextA1(s) : await nextA2(s)
    const staged = []
    const skipped = []
    for (const t of candidates) {
      if (staged.length >= count) break
      if (!s.tasks.includes(t)) { skipped.push({ task: t, reason: 'not in tasks.txt' }); continue }
      const last = lastRowFor(s.ledger, t, round)
      const status = last?.[2] ?? ''
      if (last?.[3] === 'PASS' || last?.[3] === 'FAIL') { skipped.push({ task: t, reason: `already collected (${last[3]})` }); continue }
      const dead = TERMINAL_DEATH.has(status)
      const wd = join(SDL5_DIR, t, round)
      const w = await workdirState(join(repo, wd))
      if (w.done) { skipped.push({ task: t, reason: 'DONE present but not collected — eda_sdl5_collect first' }); continue }
      if (status === 'redispatch' || status === 'stall') { skipped.push({ task: t, reason: `in flight (latest ${round} row is ${status})` }); continue }
      if (w.agentFiles > 0 && !dead) { skipped.push({ task: t, reason: 'workdir holds agent files with no death row (unknown state) — not wiping' }); continue }
      const pack = await packDirFor(repo, t)
      if (pack === null) { skipped.push({ task: t, reason: 'no taskpack found under tools/agentbench/taskpack/*/' }); continue }
      const scriptArgs = [pack, wd]
      const env = {}
      if (round === 'a2') {
        const feedback = join(SDL5_DIR, t, 'a1', 'feedback.md')
        const prev = join(SDL5_DIR, t, 'a1', 'solution')
        if (!(await existsP(join(repo, feedback)))) { skipped.push({ task: t, reason: 'no a1 feedback.md' }); continue }
        if (!(await existsP(join(repo, prev)))) { skipped.push({ task: t, reason: 'no a1 solution/ to seed prev/' }); continue }
        scriptArgs.push(feedback)
        env.PREV = prev
      }
      const res = await runScript(repo, 'tools/agentbench/agent-prep.sh', scriptArgs, { env, signal: exec?.signal, timeoutMs: 60_000 })
      if (res.code === 0) staged.push({ task: t, refreshed: w.brief, wiped: dead })
      else skipped.push({ task: t, reason: `agent-prep exit ${res.code}: ${lastLine(res.stderr || res.stdout)}` })
    }

    const lines = []
    lines.push(`staged ${staged.length} ${round} workdir(s)${staged.length === 0 ? '' : ': ' + staged.map(x => `${x.task.replace(SHORT_PREFIX, '')}${x.wiped ? ' [wiped dead attempt]' : x.refreshed ? ' [refreshed]' : ''}`).join(', ')}`)
    for (const k of skipped) lines.push(`  skipped ${k.task.replace(SHORT_PREFIX, '')}: ${k.reason}`)
    const left = candidates.length - staged.length - skipped.length
    if (left > 0) lines.push(`${left} more ${round} candidate(s) remain`)
    lines.push('log the dispatch with eda_sdl5_dispatch_log right before each subagent call')
    return { staged: staged.length, skipped: skipped.length, round, text: lines.join('\n') }
  },
}

/** Per-wave tally from waves.tsv + ledger.tsv (mirror of the wave-stats helper). */
async function waveStats(repo, wave, round) {
  const s = await readSdl5(repo)
  if (s === null) throw new Error(`eda_sdl5_wave_stats: no SDL5 sweep state under ${join(repo, SDL5_DIR)}`)
  const byWave = new Map()
  for (const w of s.waves) {
    if (w[0] === undefined || w[0] === '') continue
    if (!byWave.has(w[0])) byWave.set(w[0], [])
    byWave.get(w[0]).push(w)
  }
  const summarize = (name, rows) => {
    const tasks = [...new Set(rows.map(r => r[2]))].filter(t => t !== undefined && t !== '')
    const per = tasks.map(t => {
      const r = lastRowFor(s.ledger, t, round)
      return { task: t, status: r?.[2] ?? '', verdict: r?.[3] ?? '-', cls: r?.[4] ?? '-' }
    })
    const pass = per.filter(p => p.verdict === 'PASS')
    const fail = per.filter(p => p.verdict === 'FAIL')
    return {
      wave: name,
      span: `${rows[0][1]} .. ${rows[rows.length - 1][1]}`,
      dispatched: tasks.length,
      collected: pass.length + fail.length,
      pass: pass.length,
      fail: fail.length,
      tbFail: fail.filter(p => p.cls === 'tb-fail').length,
      timeout: fail.filter(p => p.cls === 'timeout').length,
      deaths: per.filter(p => TERMINAL_DEATH.has(p.status)).length,
      inFlight: per.filter(p => p.status === 'redispatch' || p.status === 'stall' || p.status === '').length,
      passTasks: pass.map(p => p.task.replace(SHORT_PREFIX, '')),
      failTasks: fail.map(p => `${p.task.replace(SHORT_PREFIX, '')}=${p.cls}`),
      nonTerminal: per.filter(p => p.verdict === '-').map(p => `${p.task.replace(SHORT_PREFIX, '')}=${p.status === '' ? 'no-row' : p.status}`),
    }
  }
  if (wave !== undefined) {
    if (!byWave.has(wave)) throw new Error(`eda_sdl5_wave_stats: wave ${wave} not in waves.tsv (known: ${[...byWave.keys()].join(', ') || 'none'})`)
    return { waves: [summarize(wave, byWave.get(wave))] }
  }
  return { waves: [...byWave.entries()].map(([name, rows]) => summarize(name, rows)) }
}

function waveLine(w) {
  return `${w.wave.padEnd(5)} ${w.span} dispatched=${w.dispatched} collected=${w.collected} PASS=${w.pass} FAIL=${w.fail} (tb-fail ${w.tbFail} / timeout ${w.timeout}) deaths=${w.deaths} in-flight=${w.inFlight}`
}

const waveStatsTool = {
  name: 'eda_sdl5_wave_stats',
  host: 'independent',
  description:
    'Per-wave tally of the SDL5 sweep from waves.tsv + ledger.tsv: tasks dispatched in each wave, collected verdicts, PASS/FAIL by class, deaths and attempts still in flight — the numbers behind the per-wave report table. With `wave`, also lists the PASS, FAIL (with class) and non-terminal tasks of that wave. A task redispatched in several waves is counted in each under its latest ledger row. Read-only.',
  parameters: {
    type: 'object',
    additionalProperties: false,
    properties: {
      wave: { type: 'string', description: 'Wave label (e.g. w18). Omit for one summary line per wave.' },
      round: { type: 'string', enum: ['a1', 'a2'], description: 'Ledger attempt label to read outcomes from. Default a1.' },
      repo: { type: 'string', description: 'Repository root. Defaults to the eda-cad-builder checkout.' },
    },
  },
  isConcurrencySafe: () => true,
  timeoutMs: 30_000,
  output: {
    schema: {
      type: 'object',
      additionalProperties: false,
      required: ['text'],
      properties: {
        waves: {
          type: 'array',
          items: {
            type: 'object',
            additionalProperties: false,
            required: ['wave', 'dispatched', 'collected', 'pass', 'fail', 'tbFail', 'timeout', 'deaths', 'inFlight'],
            properties: {
              wave: { type: 'string' },
              span: { type: 'string' },
              dispatched: { type: 'integer' },
              collected: { type: 'integer' },
              pass: { type: 'integer' },
              fail: { type: 'integer' },
              tbFail: { type: 'integer' },
              timeout: { type: 'integer' },
              deaths: { type: 'integer' },
              inFlight: { type: 'integer' },
            },
          },
        },
        text: { type: 'string' },
      },
    },
    render: (_args, value) => [{ type: 'text', text: value.text }],
  },
  async execute(args) {
    const repo = typeof args?.repo === 'string' && args.repo !== '' ? args.repo : DEFAULT_REPO
    const round = args?.round === 'a2' ? 'a2' : 'a1'
    const wave = typeof args?.wave === 'string' && args.wave !== '' ? args.wave : undefined
    if (wave !== undefined && !/^[A-Za-z0-9_-]+$/.test(wave)) throw new Error('eda_sdl5_wave_stats: `wave` must be a plain wave label')
    const { waves } = await waveStats(repo, wave, round)
    const lines = [`round ${round}: ${wave !== undefined ? `wave ${wave}` : `${waves.length} wave(s)`}`]
    for (const w of waves) lines.push(waveLine(w))
    if (wave !== undefined) {
      const w = waves[0]
      lines.push(`--- PASS --- ${w.passTasks.join(' ')}`)
      lines.push(`--- FAIL --- ${w.failTasks.join(' ')}`)
      lines.push(`--- non-terminal --- ${w.nonTerminal.join(' ')}`)
    }
    if (waves.length > 1) {
      const total = waves.reduce((acc, w) => ({
        d: acc.d + w.dispatched, c: acc.c + w.collected, p: acc.p + w.pass, f: acc.f + w.fail, x: acc.x + w.deaths, i: acc.i + w.inFlight,
      }), { d: 0, c: 0, p: 0, f: 0, x: 0, i: 0 })
      lines.push(`total dispatched=${total.d} collected=${total.c} PASS=${total.p} FAIL=${total.f} deaths=${total.x} in-flight=${total.i}`)
    }
    return {
      waves: waves.map(({ passTasks, failTasks, nonTerminal, ...w }) => w),
      text: lines.join('\n'),
    }
  },
}

export const inject = ['tools']

export function apply(ctx) {
  const disposers = [
    ctx.tools.register(statusTool),
    ctx.tools.register(logTool),
    ctx.tools.register(waitTool),
    ctx.tools.register(sdl5Tool),
    ctx.tools.register(collectTool),
    ctx.tools.register(dispatchLogTool),
    ctx.tools.register(triageTool),
    ctx.tools.register(stageTool),
    ctx.tools.register(waveStatsTool),
  ]
  return ctx.effect(() => () => {
    for (const dispose of disposers) dispose()
  })
}
