// Whitelisted config-file viewers for @local/llm-doctor. The page may open exactly
// these files (never credentials); each entry carries the path the gate cites.

import fs from 'node:fs'
import path from 'node:path'
import { lmstudioHome, modelDefaultsPath, profileDir } from './facts.js'

export const MAX_BYTES = 256 * 1024

export function listConfigFiles({ latestPath, logPath, modelIds = [] }) {
  const files = [
    {
      key: 'dsh.profile.patch',
      path: path.join(profileDir(), 'cordis.patch.yml'),
      description: 'DSH profile patch layer: the loader rows you edit. The gates verify the live composed configuration, so a value here that the Loader has not picked up shows as stale.',
    },
    {
      key: 'lms.server-config',
      path: path.join(lmstudioHome(), '.internal', 'http-server-config.json'),
      description: 'LM Studio HTTP server config: JIT model loading, CORS, logging, port.',
    },
  ]
  modelIds.forEach((id, index) => {
    files.push({
      key: index === 0 ? 'lms.model-defaults' : `lms.model-defaults:${id}`,
      path: modelDefaultsPath(id),
      description: `LM Studio per-model default parameters for ${id} (operation.fields = sampling, load.fields = context length and speculative decoding).`,
    })
  })
  files.push(
    { key: 'doctor.latest', path: latestPath, description: 'The latest doctor report (full JSON).' },
    { key: 'doctor.verdicts', path: logPath, description: 'Verdict log: one JSON line per run (id, time, counts, per-gate status).' },
  )
  return files
}

export function resolveFileKey(files, key) {
  const wanted = String(key ?? '')
  return files.find(f => f.key === wanted)
    ?? files.find(f => wanted.startsWith(`${f.key}:`) && (f.key === 'lms.model-defaults'))
    ?? undefined
}

/** Bounded text read: the first MAX_BYTES, with the truncation stated in the result. */
export function readConfigFile(entry) {
  const out = { key: entry.key, path: entry.path, exists: false, truncated: false, bytes: 0, content: '' }
  let stat
  try {
    stat = fs.statSync(entry.path)
  } catch {
    return out
  }
  out.exists = true
  out.bytes = stat.size
  try {
    const fd = fs.openSync(entry.path, 'r')
    try {
      const length = Math.min(stat.size, MAX_BYTES)
      const buffer = Buffer.alloc(length)
      fs.readSync(fd, buffer, 0, length, 0)
      out.content = buffer.toString('utf8')
      out.truncated = stat.size > length
    } finally {
      fs.closeSync(fd)
    }
  } catch (error) {
    out.error = String(error?.message ?? error)
  }
  return out
}
