// Shared loader for ~/.config/llama-srvd/server.conf (used by the daemon and the bench harness).
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';

export const HOME = os.homedir();

export const DEFAULTS = {
  LLAMA_SERVER_BIN: '/opt/homebrew/bin/llama-server',
  MODEL: path.join(HOME, '.lmstudio/models/lmstudio-community/Qwen4-35B-A3B-GGUF/Qwen4-35B-A3B-Q4_K_M.gguf'),
  MMPROJ: path.join(HOME, '.lmstudio/models/lmstudio-community/Qwen4-35B-A3B-GGUF/mmproj-Qwen4-35B-A3B-BF16.gguf'),
  ALIAS: 'qwen4-gguf',
  CTX: '524288',
  PARALLEL: '2',
  EXTRA_FLAGS: '--jinja',
  LISTEN_PORT: '1235',
  UPSTREAM_PORT: '1236',
  CONTROL_PORT: '1237',
  IDLE_MIN: '30',
  IDLE_MIN_PRESSURED: '5',
  MEM_FREE_PRESSURED_PCT: '25',
  COLD_START_TIMEOUT_SEC: '600',
  PRELOAD: '0',
  LOG_DIR: path.join(HOME, 'Library', 'Logs', 'llama-srvd'),
};

export const confPath = () => process.env.SRVD_CONF || path.join(HOME, '.config', 'llama-srvd', 'server.conf');

// Every KEY can be overridden with env SRVD_<KEY> (used by the alt-port tests and the bench).
export function loadConf(confPath_ = confPath()) {
  const c = { ...DEFAULTS };
  if (fs.existsSync(confPath_)) {
    for (const raw of fs.readFileSync(confPath_, 'utf8').split('\n')) {
      const line = raw.trim();
      if (!line || line.startsWith('#')) continue;
      const m = /^([A-Z_]+)\s*=\s*(.*)$/.exec(line);
      if (!m) continue;
      let v = m[2].trim();
      if ((v.startsWith('"') && v.endsWith('"')) || (v.startsWith("'") && v.endsWith("'"))) v = v.slice(1, -1);
      v = v.replace(/^\$HOME(?=\/|$)/, HOME).replace(/^~(?=\/|$)/, HOME);
      c[m[1]] = v;
    }
  }
  for (const k of Object.keys(DEFAULTS)) if (process.env[`SRVD_${k}`] !== undefined) c[k] = process.env[`SRVD_${k}`];
  return c;
}

// Build the llama-server argv for a conf (same shape the daemon and the bench spawn).
export function serverArgs(c, { port = c.UPSTREAM_PORT, alias = c.ALIAS, extraFlags = c.EXTRA_FLAGS, mmproj = c.MMPROJ } = {}) {
  const split = (s) => (s ? s.trim().split(/\s+/).filter(Boolean) : []);
  const args = ['--host', '127.0.0.1', '--port', String(port), '-m', c.MODEL, '-a', alias, '-c', c.CTX, '-np', c.PARALLEL, ...split(extraFlags)];
  if (mmproj) args.push('--mmproj', mmproj);
  return args;
}

// llama-server argv -> the flag set a result/ledger row records (everything after the fixed -m/-c/-np base).
export function flagSignature(c, opts = {}) {
  const a = serverArgs(c, opts);
  return a.slice(a.indexOf('-np') + 2).join(' ');
}
