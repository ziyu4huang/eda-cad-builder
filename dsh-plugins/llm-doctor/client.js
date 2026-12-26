// @local/llm-doctor — browser half: the `llm-doctor` main panel (gates one by one,
// verdict log, config files) and its sidebar.panellist icon. Data comes only from the
// authenticated Fetch routes the Host half registers; the page holds no logic that
// decides a verdict.

window.__ModuleLoader__.load({
  id: '@local/llm-doctor',
  factory(require) {
    const React = require('react')
    const { useState, useEffect, useMemo, useCallback } = React
    const h = React.createElement

    const STRINGS = {
      en: {
        title: 'LLM stack doctor',
        subtitle: 'DSH ↔ LM Studio settings, verified gate by gate',
        run: 'Run checks',
        runDeep: 'Deep run',
        refresh: 'Refresh',
        running: 'Running…',
        tabGates: 'Gates',
        tabLog: 'Verdict log',
        tabFiles: 'Config files',
        all: 'All',
        problems: 'Problems only',
        areaDsh: 'DSH settings',
        areaLms: 'LM Studio',
        observed: 'Observed',
        expected: 'Expected',
        why: 'Why it matters',
        hint: 'How to handle',
        evidence: 'Evidence',
        openFile: 'Open config file',
        noReport: 'No report yet — run the checks.',
        lastRun: 'Last run',
        took: 'took',
        deepTag: 'deep',
        fastTag: 'fast probes',
        files: 'Files',
        content: 'Content',
        missing: 'file missing',
        truncated: 'showing the first part of a larger file',
        load: 'Load',
        loaded: 'Loaded',
        runs: 'runs',
        status: { pass: 'PASS', warn: 'WARN', fail: 'FAIL', skip: 'SKIP', info: 'INFO' },
        idleHint: 'Each gate shows what was observed, what was expected, why it matters and how to fix it. The verdict log keeps every run.',
        loadError: 'Could not reach the doctor routes',
      },
      zh: {
        title: 'LLM 堆疊健檢',
        subtitle: '逐閘驗證 DSH ↔ LM Studio 設定',
        run: '執行檢查',
        runDeep: '深度檢查',
        refresh: '重新整理',
        running: '執行中…',
        tabGates: '閘門',
        tabLog: '判定日誌',
        tabFiles: '設定檔',
        all: '全部',
        problems: '只看問題',
        areaDsh: 'DSH 設定',
        areaLms: 'LM Studio',
        observed: '實際觀察',
        expected: '預期',
        why: '為什麼重要',
        hint: '如何處理',
        evidence: '證據',
        openFile: '開啟設定檔',
        noReport: '尚無報告 — 請先執行檢查。',
        lastRun: '最近一次',
        took: '耗時',
        deepTag: '深度',
        fastTag: '快速探針',
        files: '檔案',
        content: '內容',
        missing: '檔案不存在',
        truncated: '檔案較大，僅顯示前段',
        load: '載入',
        loaded: '已載入',
        runs: '次執行',
        status: { pass: '通過', warn: '警告', fail: '失敗', skip: '略過', info: '資訊' },
        idleHint: '每個閘門都顯示實際觀察、預期值、為什麼重要與處理方式；判定日誌保留每次執行。',
        loadError: '無法連到健檢路由',
      },
    }

    const COLOR = {
      pass: 'var(--dsw-alias-state-success-primary)',
      warn: 'var(--dsw-alias-state-warn-primary)',
      fail: 'var(--dsw-alias-state-error-primary)',
      skip: 'var(--dsw-alias-state-idle-primary)',
      info: 'var(--dsw-alias-brand-primary)',
    }
    const TEXT = { primary: 'var(--dsw-alias-label-primary)', secondary: 'var(--dsw-alias-label-secondary)' }
    const BG = { base: 'var(--dsw-alias-bg-base)', layer1: 'var(--dsw-alias-bg-layer-1)', layer2: 'var(--dsw-alias-bg-layer-2)' }
    const BORDER = { subtle: '1px solid var(--dsw-alias-border-l1)', strong: '1px solid var(--dsw-alias-border-l2)' }
    const FONT = { size: '13px', mono: 'ui-monospace, SFMono-Regular, Menlo, monospace' }

    async function getJson(path) {
      const response = await fetch(path, { credentials: 'same-origin', headers: { accept: 'application/json' } })
      let body
      try {
        body = await response.json()
      } catch {
        body = undefined
      }
      if (!response.ok) throw new Error(body?.error ?? `HTTP ${response.status}`)
      return body
    }

    function pretty(value) {
      if (value === undefined) return ''
      try {
        return typeof value === 'string' ? value : JSON.stringify(value, null, 2)
      } catch {
        return String(value)
      }
    }

    function PanelIcon({ size = 20, active = false }) {
      const stroke = active ? 'var(--dsw-alias-brand-primary)' : TEXT.secondary
      return h('svg', { width: size, height: size, viewBox: '0 0 24 24', fill: 'none', 'aria-hidden': true },
        h('rect', { x: 3, y: 4, width: 18, height: 16, rx: 3, stroke, 'stroke-width': 1.6 }),
        h('path', { d: 'M6 13h3l1.5-4 2.5 7 1.8-5 1.2 2h3', stroke, 'stroke-width': 1.7, 'stroke-linejoin': 'round', 'stroke-linecap': 'round' }))
    }

    function StatusDot({ status }) {
      return h('span', {
        'aria-hidden': true,
        style: { display: 'inline-block', width: 9, height: 9, borderRadius: '50%', background: COLOR[status] ?? COLOR.skip, flex: '0 0 auto' },
      })
    }

    function Chip({ status, count, t }) {
      return h('span', {
        style: { display: 'inline-flex', alignItems: 'center', gap: 6, padding: '2px 9px', borderRadius: 999, border: BORDER.subtle, background: BG.layer1, fontSize: FONT.size },
      }, h(StatusDot, { status }), `${t(`status.${status}`)} ${count}`)
    }

    function Button({ children, onClick, disabled, primary }) {
      return h('button', {
        type: 'button',
        onClick,
        disabled: Boolean(disabled),
        style: {
          padding: '5px 12px', borderRadius: 6, fontSize: FONT.size, cursor: disabled ? 'default' : 'pointer',
          border: primary ? '1px solid var(--dsw-alias-brand-primary)' : BORDER.strong,
          background: primary ? 'var(--dsw-alias-brand-primary)' : BG.layer1,
          color: primary ? '#fff' : TEXT.primary,
          opacity: disabled ? 0.55 : 1,
        },
      }, children)
    }

    function Field({ label, value, mono }) {
      if (!value) return null
      return h('div', { style: { marginTop: 6 } },
        h('div', { style: { color: TEXT.secondary, fontSize: '12px' } }, label),
        h('div', { style: { whiteSpace: 'pre-wrap', wordBreak: 'break-word', fontFamily: mono ? FONT.mono : undefined } }, value))
    }

    function GateCard({ gate, open, onToggle, onOpenFile, t }) {
      const showEvidence = open && gate.evidence !== undefined
      const evidence = showEvidence ? pretty(gate.evidence) : ''
      return h('div', {
        role: 'button',
        tabIndex: 0,
        'aria-expanded': open,
        onClick: onToggle,
        onKeyDown: e => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); onToggle() } },
        style: { border: BORDER.subtle, borderRadius: 8, background: BG.layer1, padding: '9px 12px', cursor: 'pointer', marginBottom: 8 },
      },
      h('div', { style: { display: 'flex', alignItems: 'flex-start', gap: 9 } },
        h('div', { style: { paddingTop: 4 } }, h(StatusDot, { status: gate.status })),
        h('div', { style: { flex: 1, minWidth: 0 } },
          h('div', { style: { display: 'flex', justifyContent: 'space-between', gap: 8, alignItems: 'baseline' } },
            h('span', { style: { fontWeight: 600 } }, gate.title),
            h('span', { style: { color: COLOR[gate.status] ?? TEXT.secondary, fontSize: '12px', fontFamily: FONT.mono, flex: '0 0 auto' } }, `${gate.id} · ${t(`status.${gate.status}`)}${gate.ms != null ? ` · ${gate.ms} ms` : ''}`)),
          h('div', { style: { color: TEXT.secondary, fontSize: '12px', marginTop: 2, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' } }, gate.observed)),
      ),
      open ? h('div', { onClick: e => e.stopPropagation(), style: { marginTop: 8, borderTop: BORDER.subtle, paddingTop: 8, cursor: 'auto' } },
        h(Field, { label: t('observed'), value: gate.observed, mono: true }),
        h(Field, { label: t('expected'), value: gate.expected }),
        h(Field, { label: t('why'), value: gate.why }),
        gate.hint ? h(Field, { label: t('hint'), value: gate.hint }) : null,
        gate.file ? h('div', { style: { marginTop: 8 } }, h(Button, { onClick: () => onOpenFile(gate.file) }, `${t('openFile')}: ${gate.file}`)) : null,
        showEvidence ? h(Field, { label: t('evidence'), value: evidence, mono: true }) : null,
      ) : null)
    }

    function makeDoctorPage(ctx, t) {
      return function DoctorPage() {
        const [report, setReport] = useState(undefined)
        const [history, setHistory] = useState([])
        const [files, setFiles] = useState([])
        const [tab, setTab] = useState('gates')
        const [busy, setBusy] = useState(false)
        const [error, setError] = useState(undefined)
        const [expanded, setExpanded] = useState({})
        const [problemsOnly, setProblemsOnly] = useState(false)
        const [file, setFile] = useState(undefined)

        const loadHistory = useCallback(async () => {
          try {
            const body = await getJson('api/llm-doctor.history')
            setHistory(body.runs ?? [])
          } catch (e) {
            setError(String(e.message ?? e))
          }
        }, [])

        const loadFiles = useCallback(async () => {
          try {
            const body = await getJson('api/llm-doctor.files')
            setFiles(body.files ?? [])
          } catch (e) {
            setError(String(e.message ?? e))
          }
        }, [])

        useEffect(() => {
          let alive = true
          ;(async () => {
            try {
              const body = await getJson('api/llm-doctor.report')
              if (alive) setReport(body.report)
            } catch (e) {
              if (alive) setError(String(e.message ?? e))
            }
          })()
          loadHistory()
          loadFiles()
          return () => { alive = false }
        }, [loadHistory, loadFiles])

        const run = useCallback(async deep => {
          setBusy(true)
          setError(undefined)
          setTab('gates')
          try {
            const body = await getJson(`api/llm-doctor.report?run=1${deep ? '&deep=1' : ''}`)
            setReport(body.report)
            setExpanded({})
            await loadHistory()
          } catch (e) {
            setError(String(e.message ?? e))
          } finally {
            setBusy(false)
          }
        }, [loadHistory])

        const openFile = useCallback(async key => {
          try {
            const body = await getJson(`api/llm-doctor.config?file=${encodeURIComponent(key)}`)
            setFile(body.file)
            setTab('files')
          } catch (e) {
            setError(String(e.message ?? e))
          }
        }, [])

        const loadReport = useCallback(async id => {
          try {
            const body = await getJson(`api/llm-doctor.history?id=${encodeURIComponent(id)}`)
            if (body.report) {
              setReport(body.report)
              setExpanded({})
              setTab('gates')
            }
          } catch (e) {
            setError(String(e.message ?? e))
          }
        }, [])

        const gates = useMemo(() => {
          const list = report?.gates ?? []
          return problemsOnly ? list.filter(g => g.status === 'fail' || g.status === 'warn') : list
        }, [report, problemsOnly])

        const summary = report?.summary
        const groups = useMemo(() => {
          const out = []
          for (const gate of gates) {
            const last = out[out.length - 1]
            if (last && last.area === gate.area) last.gates.push(gate)
            else out.push({ area: gate.area, gates: [gate] })
          }
          return out
        }, [gates])

        const tabButton = (key, label) => h('button', {
          type: 'button', onClick: () => setTab(key),
          style: {
            padding: '6px 12px', fontSize: FONT.size, cursor: 'pointer', border: 'none', background: 'transparent',
            color: tab === key ? TEXT.primary : TEXT.secondary, fontWeight: tab === key ? 600 : 400,
            borderBottom: tab === key ? '2px solid var(--dsw-alias-brand-primary)' : '2px solid transparent',
          },
        }, label)

        return h('div', {
          style: {
            height: '100%', display: 'flex', flexDirection: 'column', color: TEXT.primary, background: BG.base,
            paddingTop: 'var(--dsh-frame-top-clearance, 0px)', paddingLeft: 'var(--dsh-frame-leading-clearance, 0px)',
            boxSizing: 'border-box', fontFamily: 'inherit',
          },
        },
        h('div', { 'data-window-drag': true, style: { padding: '12px 20px 0' } },
          h('div', { style: { display: 'flex', alignItems: 'baseline', justifyContent: 'space-between', gap: 12, flexWrap: 'wrap' } },
            h('div', null,
              h('span', { style: { fontSize: '17px', fontWeight: 650 } }, t('title')),
              h('span', { style: { marginLeft: 10, color: TEXT.secondary, fontSize: FONT.size } }, t('subtitle'))),
            h('div', { style: { display: 'flex', gap: 8, alignItems: 'center' } },
              h(Button, { onClick: () => run(false), disabled: busy, primary: true }, busy ? t('running') : t('run')),
              h(Button, { onClick: () => run(true), disabled: busy }, t('runDeep')),
              h(Button, { onClick: () => { loadHistory(); loadFiles() } }, t('refresh')))),
          h('div', { style: { display: 'flex', gap: 8, alignItems: 'center', marginTop: 8, flexWrap: 'wrap' } },
            summary ? ['pass', 'warn', 'fail', 'skip', 'info'].map(s => h(Chip, { key: s, status: s, count: summary[s] ?? 0, t })) : null,
            report ? h('span', { style: { color: TEXT.secondary, fontSize: '12px' } },
              `${t('lastRun')} ${report.at.replace('T', ' ').slice(0, 19)} · ${t('took')} ${report.durationMs} ms · ${report.deep ? t('deepTag') : t('fastTag')}`) : null),
          error ? h('div', { role: 'alert', style: { marginTop: 8, color: COLOR.fail, fontSize: FONT.size } }, `${t('loadError')}: ${error}`) : null,
          h('div', { style: { display: 'flex', alignItems: 'center', gap: 4, marginTop: 10, borderBottom: BORDER.subtle } },
            tabButton('gates', t('tabGates')), tabButton('log', `${t('tabLog')} (${history.length})`), tabButton('files', t('tabFiles')),
            tab === 'gates' ? h('label', { style: { marginLeft: 'auto', fontSize: '12px', color: TEXT.secondary, display: 'inline-flex', gap: 6, alignItems: 'center', paddingBottom: 4 } },
              h('input', { type: 'checkbox', checked: problemsOnly, onChange: e => setProblemsOnly(e.target.checked) }), t('problems')) : null)),
        h('div', { style: { flex: 1, overflow: 'auto', padding: '12px 20px 24px' } },
          tab === 'gates' ? (report ? groups.map(group => h('section', { key: group.area, style: { marginBottom: 14 } },
            h('h3', { style: { margin: '4px 0 8px', fontSize: '13px', color: TEXT.secondary, textTransform: 'uppercase', letterSpacing: 0.4 } }, group.area === 'dsh' ? t('areaDsh') : t('areaLms')),
            group.gates.map(g => h(GateCard, {
              key: g.id, gate: g, t,
              open: Boolean(expanded[g.id]),
              onToggle: () => setExpanded(prev => ({ ...prev, [g.id]: !prev[g.id] })),
              onOpenFile: openFile,
            })))) : h('p', { style: { color: TEXT.secondary } }, t('noReport'))) : null,
          tab === 'gates' && !problemsOnly ? h('p', { style: { color: TEXT.secondary, fontSize: '12px', marginTop: 4 } }, t('idleHint')) : null,
          tab === 'log' ? (history.length === 0 ? h('p', { style: { color: TEXT.secondary } }, t('noReport')) : h('table', { style: { borderCollapse: 'collapse', width: '100%', fontSize: FONT.size } },
            h('thead', null, h('tr', null, [t('lastRun'), 'PASS / WARN / FAIL / SKIP', t('deepTag'), ''].map((label, i) => h('th', { key: i, style: { textAlign: 'left', padding: '6px 8px', color: TEXT.secondary, fontWeight: 500, borderBottom: BORDER.strong } }, label)))),
            h('tbody', null, history.map(r => h('tr', { key: r.id, style: { borderBottom: BORDER.subtle } },
              h('td', { style: { padding: '6px 8px', fontFamily: FONT.mono } }, r.at.replace('T', ' ').slice(0, 19)),
              h('td', { style: { padding: '6px 8px', fontFamily: FONT.mono } }, `${r.summary.pass} / ${r.summary.warn} / ${r.summary.fail} / ${r.summary.skip}`),
              h('td', { style: { padding: '6px 8px' } }, r.deep ? t('deepTag') : t('fastTag')),
              h('td', { style: { padding: '6px 8px' } }, h(Button, { onClick: () => loadReport(r.id) }, t('load')))))))) : null,
          tab === 'files' ? h('div', { style: { display: 'grid', gridTemplateColumns: 'minmax(220px, 32%) 1fr', gap: 12, height: '100%' } },
            h('ul', { style: { listStyle: 'none', margin: 0, padding: 0 } }, files.map(f => h('li', { key: f.key, style: { marginBottom: 6 } },
              h('div', { role: 'button', tabIndex: 0, onClick: () => openFile(f.key), onKeyDown: e => { if (e.key === 'Enter') openFile(f.key) } },
                h('div', { style: { fontFamily: FONT.mono, fontSize: FONT.size, color: file?.key === f.key ? 'var(--dsw-alias-brand-primary)' : TEXT.primary, cursor: 'pointer' } }, f.key),
                h('div', { style: { color: TEXT.secondary, fontSize: '12px' } }, f.path)),
              h('div', { style: { color: TEXT.secondary, fontSize: '12px', margin: '2px 0 6px' } }, f.description)))),
            file ? h('div', { style: { minWidth: 0 } },
              h('div', { style: { color: TEXT.secondary, fontSize: '12px', marginBottom: 4 } }, `${file.path} · ${file.exists ? `${file.bytes} B${file.truncated ? ` · ${t('truncated')}` : ''}` : t('missing')}`),
              h('pre', { style: { margin: 0, padding: 10, background: BG.layer2, border: BORDER.subtle, borderRadius: 8, fontSize: '12px', fontFamily: FONT.mono, whiteSpace: 'pre-wrap', wordBreak: 'break-word', maxHeight: '70vh', overflow: 'auto' } }, file.content || '')) : null) : null))
      }
    }

    return {
      inject: ['slots', 'locale'],
      apply(ctx) {
        let translate
        ctx.effect(() => {
          const disposers = []
          for (const [locale, dict] of [['en', STRINGS.en], ['zh', STRINGS.zh], ['zh-TW', STRINGS.zh]]) {
            try {
              disposers.push(ctx.locale.register('llm-doctor', locale, dict))
            } catch {
              // a locale id this Host does not list is simply not registered
            }
          }
          return () => disposers.forEach(d => d?.())
        })
        translate = ctx.locale.bind('llm-doctor')
        const t = key => {
          const value = translate?.(key)
          return typeof value === 'string' && value ? value : (STRINGS.en[key] ?? key)
        }

        function useLocale() {
          const [, force] = useState(0)
          useEffect(() => ctx.locale.subscribe(() => force(n => n + 1)), [])
        }

        const DoctorPage = () => {
          useLocale()
          return makeDoctorPage(ctx, t)()
        }

        ctx.slots.inject('sidebar.panellist', () => ctx.slots.register(
          { name: 'sidebar.panellist', id: 'llm-doctor', order: 20, label: () => t('title') },
          PanelIcon,
        ))
        ctx.slots.inject('main', () => ctx.slots.register(
          { name: 'main', key: 'llm-doctor' },
          DoctorPage,
        ))
      },
    }
  },
})
