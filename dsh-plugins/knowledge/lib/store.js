// Pitfall knowledge store for @local/dsh-knowledge: one JSON object per line in
// ~/.dsh/knowledge/pitfalls.jsonl. Records are plain JSON so the page, the agent tool,
// the system-prompt digest and a human reading the file all see the same knowledge.
//
// Record shape:
//   id        K0001 (assigned on add)
//   at        ISO time of the record
//   scope     dsh | dsh-plugin | lmstudio | model | shell | git | eda | other
//   project   "*" (applies everywhere) or a workspace directory basename
//   title     one line, what the pitfall is
//   symptom   what you saw
//   rootCause why it happened
//   fix       what to do instead (the line the digest shows)
//   evidence  [] pointers (paths, docs sections, report files)
//   tags      [] free-form keywords
//   detect?   { tool: "bash", pattern: "<regex>", advice: "<one-line reminder>" }
//             — when a call of that tool matches, the advice is appended to its result.

import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'

export const SCOPES = ['dsh', 'dsh-plugin', 'lmstudio', 'model', 'shell', 'git', 'eda', 'other']

export function defaultStorePath() {
  return path.join(process.env.DSH_HOME || path.join(os.homedir(), '.dsh'), 'knowledge', 'pitfalls.jsonl')
}

export function normalizeRecord(input) {
  const text = v => (typeof v === 'string' ? v.trim() : '')
  const rec = {
    id: text(input.id) || undefined,
    at: text(input.at) || new Date().toISOString(),
    scope: SCOPES.includes(input.scope) ? input.scope : 'other',
    project: text(input.project) || '*',
    title: text(input.title),
    symptom: text(input.symptom),
    rootCause: text(input.rootCause),
    fix: text(input.fix),
    evidence: Array.isArray(input.evidence) ? input.evidence.map(String) : [],
    tags: Array.isArray(input.tags) ? input.tags.map(t => String(t).trim().toLowerCase()).filter(Boolean) : [],
  }
  if (input.detect && typeof input.detect === 'object') {
    const pattern = text(input.detect.pattern)
    if (pattern) {
      let regex
      try {
        regex = new RegExp(pattern, 'i')
      } catch (error) {
        throw new Error(`detect.pattern is not a valid regex: ${error.message}`)
      }
      rec.detect = { tool: text(input.detect.tool) || 'bash', pattern, advice: text(input.detect.advice) }
      rec.detect.__regex = regex
    }
  }
  if (!rec.title) throw new Error('title is required')
  if (!rec.symptom) throw new Error('symptom is required')
  if (!rec.rootCause) throw new Error('rootCause is required')
  if (!rec.fix) throw new Error('fix is required')
  return rec
}

function publicRecord(rec) {
  const { __regex, ...detect } = rec.detect ?? {}
  return { ...rec, detect: rec.detect ? detect : undefined }
}

export function createStore(filePath) {
  function load() {
    let lines
    try {
      lines = fs.readFileSync(filePath, 'utf8').split('\n').filter(Boolean)
    } catch {
      return []
    }
    const out = []
    for (const line of lines) {
      try {
        out.push(normalizeRecord(JSON.parse(line)))
      } catch {
        // a malformed line is skipped, never rewritten (the store only grows by add())
      }
    }
    return out
  }

  function save(records) {
    fs.mkdirSync(path.dirname(filePath), { recursive: true })
    const tmp = `${filePath}.tmp`
    fs.writeFileSync(tmp, records.map(r => JSON.stringify(publicRecord(r))).join('\n') + '\n')
    fs.renameSync(tmp, filePath)
  }

  function add(input) {
    const records = load()
    const rec = normalizeRecord(input)
    const key = rec.title.toLowerCase().replace(/\s+/g, ' ')
    const dup = records.find(r => r.title.toLowerCase().replace(/\s+/g, ' ') === key)
    if (dup) return { record: dup, created: false }
    const max = records.reduce((m, r) => /^K(\d{4})$/.test(r.id ?? '') ? Math.max(m, Number(r.id.slice(1))) : m, 0)
    rec.id = `K${String(max + 1).padStart(4, '0')}`
    // "newest" must mean insertion order even when records are added within one millisecond
    const last = records[records.length - 1]
    if (last && Date.parse(rec.at) <= Date.parse(last.at)) rec.at = new Date(Date.parse(last.at) + 1).toISOString()
    records.push(rec)
    save(records)
    return { record: rec, created: true }
  }

  function get(id) {
    return load().find(r => r.id === String(id ?? ''))
  }

  /** Lower-cased tokens; hyphenated words also contribute their parts and plurals their singular. */
  function tokens(text) {
    const raw = String(text ?? '').toLowerCase().split(/[^\p{L}\p{N}_]+/u)
    const out = []
    for (const t of raw) {
      if (t.length < 2) continue
      out.push(t)
      if (t.endsWith('s') && t.length > 3) out.push(t.slice(0, -1))
      if (t.includes('-')) for (const part of t.split('-')) if (part.length >= 2) out.push(part)
    }
    return out
  }

  /** Weighted keyword search; `project` keeps records tagged for that workspace or "*". */
  function search(query, { scope, project, limit = 8 } = {}) {
    const q = tokens(query)
    const wanted = new Set(q)
    const scored = []
    for (const rec of load()) {
      if (scope && rec.scope !== scope) continue
      if (project && rec.project !== '*' && rec.project !== project) continue
      let score = 0
      const fields = [[rec.title, 4], [rec.tags.join(' '), 3], [rec.scope, 2], [rec.symptom, 1], [rec.rootCause, 1], [rec.fix, 1]]
      for (const [text, weight] of fields) {
        for (const t of tokens(text)) if (wanted.has(t)) score += weight
      }
      // a tag that equals the whole query is a strong signal
      if (rec.tags.includes(String(query ?? '').trim().toLowerCase())) score += 6
      if (score > 0) scored.push({ record: rec, score })
    }
    scored.sort((a, b) => b.score - a.score || String(b.record.at).localeCompare(String(a.record.at)))
    return scored.slice(0, limit).map(s => ({ ...publicRecord(s.record), score: s.score }))
  }

  /** Records whose detect pattern matches a call of `tool` with this text. */
  function detect(tool, text) {
    const out = []
    for (const rec of load()) {
      if (rec.detect && rec.detect.tool === tool && rec.detect.__regex.test(String(text ?? ''))) out.push({ record: publicRecord(rec), advice: rec.detect.advice })
    }
    return out
  }

  /** The newest records that apply to a workspace (or everywhere), for the prompt digest. */
  function forProject(project, limit = 8) {
    return load()
      .filter(r => r.project === '*' || r.project === project)
      .sort((a, b) => String(b.at).localeCompare(String(a.at)))
      .slice(0, limit)
      .map(publicRecord)
  }

  function stats() {
    const byScope = {}
    let withDetect = 0
    for (const r of load()) {
      byScope[r.scope] = (byScope[r.scope] ?? 0) + 1
      if (r.detect) withDetect += 1
    }
    return { total: Object.values(byScope).reduce((a, b) => a + b, 0), byScope, withDetect, path: filePath }
  }

  return { filePath, load, add, get, search, detect, forProject, stats }
}

export function formatRecord(rec, { brief = false } = {}) {
  const lines = [`[${rec.id}] ${rec.title} (${rec.scope}${rec.project !== '*' ? `, ${rec.project}` : ''})`]
  if (brief) {
    lines.push(`  → ${rec.fix}`)
    return lines.join('\n')
  }
  lines.push(`  symptom: ${rec.symptom}`)
  lines.push(`  root cause: ${rec.rootCause}`)
  lines.push(`  fix: ${rec.fix}`)
  if (rec.tags.length) lines.push(`  tags: ${rec.tags.join(', ')}`)
  if (rec.evidence.length) lines.push(`  evidence: ${rec.evidence.join(' | ')}`)
  if (rec.detect) lines.push(`  detect: ${rec.detect.tool} /${rec.detect.pattern}/ → ${rec.detect.advice}`)
  return lines.join('\n')
}
