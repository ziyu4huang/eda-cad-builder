// Self-test outside DSH: collects facts with a stub Host context (no config-editor,
// no credentials seam) against the live LM Studio server, evaluates every gate and
// prints the verdict. Run: node lib/selftest.mjs [deep]

import path from 'node:path'
import os from 'node:os'
import { collectFacts, resolveConfig } from './facts.js'
import { buildGates } from './gates.js'
import { countGates, summarize } from './report.js'

const deep = process.argv.includes('deep')
// Outside DSH there is no config-editor seam, so the self-test stands in the live profile's
// rows (same shape as cordis.patch.yml) to exercise the DSH gates too; LM Studio is real.
const MODEL = {
  id: 'qwen/qwen4-35b-a3b',
  contextWindow: 500224,
  maxTokens: 24576,
  reasoningEfforts: { off: 'none', low: 'low', high: 'high', xhigh: 'xhigh' },
}
const stub = {
  get(key) {
    if (key === 'credentials') return { describe: async () => ({ configured: true, source: 'selftest', writable: true }) }
    if (key !== 'configEditor') return undefined
    return {
      configuration: () => [
        { entry: { options: { name: '@deepseek-ai/dsh-llm-pi-ai' } }, inherited: {}, override: { providers: { lmstudio: { apiKeyEnv: 'LMSTUDIO_RESPONSES_QWEN4_35B_A3B_API_KEY', api: 'openai-completions', baseURL: process.env.LMSTUDIO_BASE_URL ?? 'http://127.0.0.1:1234/v1', defaultMaxTokens: 32768, reasoning: 'high', models: [MODEL] } } } },
        { entry: { options: { name: '@deepseek-ai/dsh-subagent' } }, inherited: {}, override: { maxActiveSubagents: 2 } },
        { entry: { options: { name: '@deepseek-ai/dsh-tool-subagent/model-selection-settings', id: 'subagent-model-selection-settings' } }, inherited: {}, override: { enabled: true, allowedModels: [{ provider: 'lmstudio', model: MODEL.id }, { provider: 'zai-coding-plan', model: 'glm-5.4' }], defaultModel: { provider: 'zai-coding-plan', model: 'glm-5.3-flash' } } },
        { entry: { options: { name: '@deepseek-ai/dsh-agent-default-model' } }, inherited: {}, override: { provider: 'zai-coding-plan', model: 'glm-5.3-flash' } },
      ],
    }
  },
}
const cfg = resolveConfig({})
const facts = await collectFacts(stub, cfg, { deep })
const gates = buildGates(facts, { deep })
const report = {
  id: 'selftest',
  at: new Date().toISOString(),
  durationMs: 0,
  deep,
  summary: countGates(gates),
  gates,
  reportPath: '(not saved)',
}
for (const g of gates) {
  if (g.status === 'skip' && g.observed === 'DSH composed configuration not readable') continue
  if (!g.observed) throw new Error(`gate ${g.id} has no observed value`)
}
console.log(summarize(report))
const bad = gates.filter(g => !['pass', 'warn', 'fail', 'skip', 'info'].includes(g.status))
if (bad.length) throw new Error(`bad statuses: ${bad.map(g => g.id).join(', ')}`)
console.log('\ngates:')
for (const g of gates) console.log(`  ${g.status.padEnd(4)} ${g.id.padEnd(34)} ${g.observed.slice(0, 110)}`)

// ---- Host wiring: apply() with a stub context, then drive the tool, the command and the routes.
const { apply } = await import('../index.js')
const captured = { tools: [], commands: [], routes: [] }
const hostCtx = {
  get(key) { return stub.get(key) },
  effect(fn) { const dispose = fn(); return dispose },
  tools: { register: tool => { captured.tools.push(tool); return () => {} } },
}
const commands = { register: def => { captured.commands.push(def); return () => {} } }
const connection = { fetch: { register: route => { captured.routes.push(route); return async () => {} } } }
hostCtx.get = key => (key === 'commands' ? commands : key === 'connection' ? connection : stub.get(key))
apply(hostCtx, { dataDir: path.join(os.tmpdir(), 'llm-doctor-selftest') })
if (captured.tools.length !== 1 || captured.tools[0].name !== 'llm_doctor') throw new Error('tool not registered')
if (captured.commands.length !== 1 || captured.commands[0].name !== 'llm-doctor') throw new Error('command not registered')
const paths = captured.routes.map(r => r.path).sort()
const expected = ['/api/llm-doctor.config', '/api/llm-doctor.files', '/api/llm-doctor.history', '/api/llm-doctor.report']
if (JSON.stringify(paths) !== JSON.stringify(expected)) throw new Error(`routes ${paths.join(',')}`)
const tool = captured.tools[0]
const run = await tool.execute({ action: 'run' })
if (!run.ok && !run.text.includes('[FAIL]')) throw new Error(`tool run text malformed: ${run.text.slice(0, 200)}`)
const configResult = await tool.execute({ action: 'config', file: 'dsh.profile.patch' })
if (!configResult.text.includes('cordis.patch.yml')) throw new Error('config read failed')
const hist = await tool.execute({ action: 'history' })
if (!/pass \//.test(hist.text)) throw new Error('history empty')
const files = await (await captured.routes.find(r => r.path === '/api/llm-doctor.files').fetch(new Request('http://h/api/llm-doctor.files'))).json()
if (!files.files.some(f => f.key === 'dsh.profile.patch')) throw new Error('files route malformed')
const head = await captured.routes.find(r => r.path === '/api/llm-doctor.report').fetch(new Request('http://h/api/llm-doctor.report', { method: 'HEAD' }))
if (head.status !== 200 || head.body !== null) throw new Error('HEAD handling wrong')
const routeReport = await (await captured.routes.find(r => r.path === '/api/llm-doctor.report').fetch(new Request('http://h/api/llm-doctor.report?run=1'))).json()
if (!routeReport.report?.gates?.length) throw new Error('report route malformed')
const badFile = await captured.routes.find(r => r.path === '/api/llm-doctor.config').fetch(new Request('http://h/api/llm-doctor.config?file=../../etc/passwd'))
if (badFile.status !== 400) throw new Error('unknown file key must be 400')
const cmd = await captured.commands[0].handler({ rawInput: '' })
if (cmd.kind !== 'success') throw new Error(`command failed: ${cmd.text}`)
console.log(`\nhost wiring OK: tool, command, ${captured.routes.length} routes (GET/HEAD/400 paths), command text ${cmd.text.split('\n')[0]}`)
