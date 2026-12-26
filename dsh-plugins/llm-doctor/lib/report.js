// Verdict-log persistence for @local/llm-doctor: one JSON report per run, a
// latest.json pointer, and one line per run in verdicts.jsonl. Everything is plain
// JSON so the page, the agent tool and a human reading the file see the same verdict.

import fs from 'node:fs'
import path from 'node:path'

const ID_RE = /^[A-Za-z0-9_.-]+$/

export function createStore(dataDir) {
  const reportsDir = path.join(dataDir, 'reports')
  const latestPath = path.join(dataDir, 'latest.json')
  const logPath = path.join(dataDir, 'verdicts.jsonl')

  function save(report) {
    fs.mkdirSync(reportsDir, { recursive: true })
    fs.writeFileSync(path.join(reportsDir, `${report.id}.json`), JSON.stringify(report, null, 2))
    fs.writeFileSync(latestPath, JSON.stringify(report, null, 2))
    fs.appendFileSync(logPath, JSON.stringify({
      id: report.id,
      at: report.at,
      durationMs: report.durationMs,
      deep: report.deep,
      summary: report.summary,
      gates: report.gates.map(g => [g.id, g.status]),
    }) + '\n')
    return report
  }

  function latest() {
    try {
      return JSON.parse(fs.readFileSync(latestPath, 'utf8'))
    } catch {
      return undefined
    }
  }

  function list(limit = 50) {
    let lines
    try {
      lines = fs.readFileSync(logPath, 'utf8').split('\n').filter(Boolean)
    } catch {
      return []
    }
    const out = []
    for (const line of lines.slice(-Math.max(1, limit)).reverse()) {
      try {
        out.push(JSON.parse(line))
      } catch {
        // a torn last line is not a verdict; skip it
      }
    }
    return out
  }

  function get(id) {
    const key = String(id ?? '')
    if (!ID_RE.test(key)) return undefined
    try {
      return JSON.parse(fs.readFileSync(path.join(reportsDir, `${key}.json`), 'utf8'))
    } catch {
      return undefined
    }
  }

  return { dataDir, reportsDir, latestPath, logPath, save, latest, list, get }
}

const ORDER = { fail: 0, warn: 1, skip: 2, info: 3, pass: 4 }

export function countGates(gates) {
  const summary = { pass: 0, warn: 0, fail: 0, skip: 0, info: 0, total: gates.length }
  for (const g of gates) summary[g.status] = (summary[g.status] ?? 0) + 1
  return summary
}

/** Bounded plain-text verdict: counts, then every gate that is not a pass, then the report path. */
export function summarize(report) {
  if (!report) return 'No report has been run yet.'
  const s = report.summary
  const lines = [
    `LLM-stack doctor ${report.id}${report.deep ? ' (deep)' : ''}: ${s.pass} pass / ${s.warn} warn / ${s.fail} fail / ${s.skip} skip / ${s.info} info in ${report.durationMs} ms`,
  ]
  const problems = report.gates.filter(g => g.status !== 'pass' && g.status !== 'info')
  if (problems.length === 0) lines.push('Every gate passed.')
  for (const g of problems) {
    lines.push(`[${g.status.toUpperCase()}] ${g.id} — ${g.title}`)
    lines.push(`  observed: ${g.observed}`)
    if (g.hint) lines.push(`  hint: ${g.hint}`)
  }
  lines.push(`report: ${report.reportPath}`)
  return lines.join('\n')
}
