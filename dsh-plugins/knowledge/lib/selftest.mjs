// Self-test outside DSH: the store against a temp file, then apply() with stub Host seams
// (tools, commands, systemPrompt, connection, ctx.on) driving the tool, the command, the
// post-execute advisory, the digest text and both routes. Run: node lib/selftest.mjs

import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'
import { createStore, formatRecord, SCOPES } from './store.js'

let failures = 0
function expectSilent() {}
function expect(condition, label) {
  if (condition) console.log(`  PASS ${label}`)
  else { console.log(`  FAIL ${label}`); failures += 1 }
}

const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'dsh-knowledge-'))
const storePath = path.join(dir, 'pitfalls.jsonl')

console.log('store')
const store = createStore(storePath)
expect(store.load().length === 0, 'empty store loads as []')
const a = store.add({ scope: 'shell', title: 'BSD sed double $d deletes one line', symptom: 'two -e $d', rootCause: 'same line matched twice', fix: 'run twice', tags: ['sed', 'bsd'], detect: { tool: 'bash', pattern: "-e '\\$d'\\s+-e '\\$d'", advice: 'run it twice' } })
expect(a.created && a.record.id === 'K0001', 'first add gets K0001')
const dup = store.add({ scope: 'shell', title: 'BSD  sed double $d deletes one line', symptom: 'x', rootCause: 'y', fix: 'z' })
expect(!dup.created && dup.record.id === 'K0001', 'duplicate title is not re-added')
store.add({ scope: 'lmstudio', title: 'LM Studio ignores thinking budgets', symptom: 'budget 50 still 4000 reasoning tokens', rootCause: 'not implemented', fix: 'cap with max_tokens', tags: ['lmstudio', 'thinking_budget'], detect: { tool: 'bash', pattern: 'thinking_token_budget', advice: 'ignored by LM Studio' } })
store.add({ scope: 'eda', project: 'eda-cad-builder', title: 'SDL5 ledger rows via sdl5-ledger-row.sh', symptom: '10-field rows', rootCause: 'printf arg count', fix: 'use the script', tags: ['ledger'] })
expect(store.get('K0002').title.startsWith('LM Studio'), 'get by id')
const hits = store.search('thinking budget')
expect(hits.length >= 1 && hits[0].id === 'K0002', 'search finds the thinking-budget record first (hyphen + plural tolerant)')
expect(store.search('budgets')[0]?.id === 'K0002', 'plural query matches singular text')
expect(store.search('ledger', { project: 'other-project' }).length === 0 && store.search('ledger', { project: 'eda-cad-builder' }).length === 1, 'project filter keeps workspace records')
expect(store.detect('bash', "sed -i '' -e '$d' -e '$d' file").length === 1, 'detect matches the sed command')
expect(store.detect('bash', 'ls -la').length === 0, 'detect ignores unrelated commands')
expect(store.forProject('eda-cad-builder', 10).length === 3 && store.forProject('elsewhere', 10).length === 2, 'forProject: * + own workspace')
let rejected = false
try { store.add({ scope: 'shell', title: 'no fix', symptom: 's', rootCause: 'r', fix: '' }) } catch { rejected = true }
expect(rejected, 'record without fix is rejected')
fs.appendFileSync(storePath, '{not json\n')
expect(store.load().length === 3, 'malformed line is skipped')
expect(SCOPES.includes('dsh-plugin') && formatRecord(a.record).includes('fix: run twice'), 'formatRecord carries the fix')

console.log('host wiring')
const { apply } = await import('../index.js')
const captured = { tools: [], commands: [], routes: [], events: {}, sections: [], guards: [] }
const systemPrompt = {
  getSectionOrder: () => 600,
  section: def => { captured.sections.push(def); return () => {} },
}
const stub = {
  effect(fn) { return fn() },
  on(name, fn) { captured.events[name] = fn; return () => {} },
  tools: {
    register: tool => { captured.tools.push(tool); return () => {} },
    guard: fn => { captured.guards.push(fn); return () => {} },
  },
  get(key) {
    if (key === 'commands') return { register: def => { captured.commands.push(def); return () => {} } }
    if (key === 'connection') return { fetch: { register: route => { captured.routes.push(route); return async () => {} } } }
    if (key === 'systemPrompt') return systemPrompt
    return undefined
  },
}
apply(stub, { storePath: path.join(dir, 'seeded.jsonl'), digestMax: 5 })
const seeded = createStore(path.join(dir, 'seeded.jsonl')).stats()
expect(seeded.total >= 10, `seed loaded (${seeded.total} records)`)
const tool = captured.tools[0]
expect(tool?.name === 'dsh_knowledge', 'tool registered')
expect(captured.commands[0]?.name === 'knowledge', 'command registered')
expect(typeof captured.events['tools/post-execute'] === 'function', 'post-execute listener registered')
const guard = captured.guards[0]
expect(typeof guard === 'function', 'loop-breaker guard registered')
const agentA = { id: 'agent-A' }, agentB = { id: 'agent-B' }
const call = (name, args, agent = agentA) => ({ name, arguments: args, agent })
let denied
for (let i = 1; i <= 8; i++) denied = guard(call('bash', { command: 'cat prev/gate_target.sv' }))
expect(denied === undefined, 'guard allows up to maxRepeats identical calls')
denied = guard(call('bash', { command: 'cat prev/gate_target.sv' }))
expect(typeof denied === 'string' && denied.includes('loop breaker'), 'guard denies the 9th identical call in a row')
expect(guard(call('bash', { command: 'cat prev/other.sv' })) === undefined, 'a different call resets the counter')
expect(guard(call('bash', { command: 'cat prev/gate_target.sv' }, agentB)) === undefined, 'counters are per agent')
expect(guard(call('job_output', { job_id: 'j1' })) === undefined, 'polling tools are exempt')
for (let i = 0; i < 20; i++) expectSilent(guard(call('job_output', { job_id: 'j1' })))
expect(guard(call('job_output', { job_id: 'j1' })) === undefined, 'exempt tools never trip the breaker')
expect(guard(call('bash', { command: 'ab.py selfcheck' })) === undefined && guard(call('edit', { a: 1 })) === undefined && guard(call('bash', { command: 'ab.py selfcheck' })) === undefined, 'edit/selfcheck alternation is never a loop')
expect(captured.sections[0]?.name === 'dsh-knowledge' && captured.sections[0]?.order === 610, 'prompt digest section registered at TEAM_POLICY+10')
const search = await tool.execute({ action: 'search', query: 'thinking budget' })
expect(search.ok && search.text.includes('K'), 'tool search')
const added = await tool.execute({ action: 'add', scope: 'git', title: 'selftest record', symptom: 's', rootCause: 'r', fix: 'f', tags: ['selftest'] })
expect(added.ok && /added K\d{4}/.test(added.text), 'tool add')
const check = await tool.execute({ action: 'check', command: 'curl ... thinking_token_budget: 50' })
expect(check.ok && check.text.includes('ignores thinking_token_budget'), 'tool check matches detect')
const stats = await tool.execute({ action: 'stats' })
expect(stats.ok && /records/.test(stats.text), 'tool stats')
const bad = await tool.execute({ action: 'add', title: 'incomplete' })
expect(!bad.ok && /failed/.test(bad.text), 'tool add rejects incomplete record (negative control)')
const cmd = await captured.commands[0].handler({ rawInput: 'sed' })
expect(cmd.kind === 'success' && cmd.text.includes('→'), 'command search')
const post = captured.events['tools/post-execute']
let nextCalls = 0
const next = async () => { nextCalls += 1; return { kind: 'accept' } }
const base = { name: 'bash', arguments: { command: "sed -i '' -e '$d' -e '$d' x" } }
const advised = await post(base, { isError: false, value: null, content: [{ type: 'text', text: 'ok' }] }, next)
expect(advised.kind === 'accept' && advised.content.length === 2 && advised.content[1].text.includes('known pitfall'), 'advisory appended to a matching bash result')
const untouched = await post({ name: 'bash', arguments: { command: 'ls' } }, { isError: false, value: null, content: [] }, next)
expect(untouched.kind === 'accept' && nextCalls === 1, 'unmatched command passes through next()')
const otherTool = await post({ name: 'read', arguments: {} }, { isError: false, value: null, content: [] }, next)
expect(nextCalls === 2, 'non-bash tools are never touched')
const digest = captured.sections[0].text({ session: { header: { cwd: '/x/eda-cad-builder' } } })
expect(digest.includes('Known pitfalls') && digest.includes('SDL5 dispatch') && digest.includes('Shared working tree') && !digest.includes('DSH cannot send sampling'), 'digest lists workspace + global records')
const list = await (await captured.routes.find(r => r.path === '/api/dsh-knowledge.list').fetch(new Request('http://h/api/dsh-knowledge.list?q=sed'))).json()
expect(list.records.length >= 1 && list.records.some(r => /BSD sed/.test(r.title)) && !list.records.some(r => /thinking budget/.test(r.title)), 'list route with query')
const head = await captured.routes.find(r => r.path === '/api/dsh-knowledge.get').fetch(new Request('http://h/api/dsh-knowledge.get?id=K0001', { method: 'HEAD' }))
expect(head.status === 200 && head.body === null, 'get route HEAD has no body')
const missing = await captured.routes.find(r => r.path === '/api/dsh-knowledge.get').fetch(new Request('http://h/api/dsh-knowledge.get?id=NOPE'))
expect(missing.status === 404, 'get route unknown id → 404')

fs.rmSync(dir, { recursive: true, force: true })
if (failures) { console.error(`dsh-knowledge selftest: FAIL (${failures})`); process.exit(1) }
console.log('dsh-knowledge selftest: PASS')
