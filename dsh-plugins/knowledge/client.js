// @local/dsh-knowledge — browser half: the `knowledge` main panel (search, scope filter,
// every pitfall as an expandable card) and its sidebar.panellist icon. Read-only: records
// are added through the dsh_knowledge tool (or /knowledge); the page only reads the
// authenticated Fetch routes the Host half registers.

window.__ModuleLoader__.load({
  id: '@local/dsh-knowledge',
  factory(require) {
    const React = require('react')
    const { useState, useEffect, useMemo, useCallback } = React
    const h = React.createElement

    const STRINGS = {
      en: {
        title: 'Knowledge base',
        subtitle: 'pitfalls worth never stepping on again',
        search: 'Search symptoms, causes, fixes, tags…',
        all: 'All',
        refresh: 'Refresh',
        symptom: 'Symptom', rootCause: 'Root cause', fix: 'Fix', evidence: 'Evidence', tags: 'Tags', detect: 'Auto-advice',
        detectText: pattern => `When a bash command matches /${pattern}/, the fix is appended to its result.`,
        empty: 'No record matches.',
        addHint: 'Add records through the agent: dsh_knowledge action=add (or ask the agent to remember the pitfall).',
        total: n => `${n} records`,
        loadError: 'Could not reach the knowledge routes',
        project: 'workspace',
      },
      zh: {
        title: '知識庫',
        subtitle: '踩過就不該再踩的坑',
        search: '搜尋症狀、根因、修法、標籤…',
        all: '全部',
        refresh: '重新整理',
        symptom: '症狀', rootCause: '根因', fix: '修法', evidence: '證據', tags: '標籤', detect: '自動提醒',
        detectText: pattern => `bash 指令符合 /${pattern}/ 時，修法會附加在該次工具結果後面。`,
        empty: '沒有符合的紀錄。',
        addHint: '新增紀錄請透過 agent：dsh_knowledge action=add（或直接請 agent 記住這個坑）。',
        total: n => `${n} 筆紀錄`,
        loadError: '無法連到知識庫路由',
        project: '工作區',
      },
    }

    const SCOPE_COLOR = {
      dsh: 'var(--dsw-alias-brand-primary)', 'dsh-plugin': 'var(--dsw-alias-brand-primary)', lmstudio: 'var(--dsw-alias-state-success-primary)',
      model: 'var(--dsw-alias-state-warn-primary)', shell: 'var(--dsw-alias-state-error-primary)', git: 'var(--dsw-alias-state-error-primary)',
      eda: 'var(--dsw-alias-brand-primary)', other: 'var(--dsw-alias-state-idle-primary)',
    }
    const TEXT = { primary: 'var(--dsw-alias-label-primary)', secondary: 'var(--dsw-alias-label-secondary)' }
    const BG = { base: 'var(--dsw-alias-bg-base)', layer1: 'var(--dsw-alias-bg-layer-1)', layer2: 'var(--dsw-alias-bg-layer-2)' }
    const BORDER = { subtle: '1px solid var(--dsw-alias-border-l1)', strong: '1px solid var(--dsw-alias-border-l2)' }
    const FONT = { size: '13px', mono: 'ui-monospace, SFMono-Regular, Menlo, monospace' }

    async function getJson(pathname) {
      const response = await fetch(pathname, { credentials: 'same-origin', headers: { accept: 'application/json' } })
      let body
      try {
        body = await response.json()
      } catch {
        body = undefined
      }
      if (!response.ok) throw new Error(body?.error ?? `HTTP ${response.status}`)
      return body
    }

    function PanelIcon({ size = 20, active = false }) {
      const stroke = active ? 'var(--dsw-alias-brand-primary)' : TEXT.secondary
      return h('svg', { width: size, height: size, viewBox: '0 0 24 24', fill: 'none', 'aria-hidden': true },
        h('path', { d: 'M5 4h9a3 3 0 0 1 3 3v13H8a3 3 0 0 1-3-3V4z', stroke, 'stroke-width': 1.6, 'stroke-linejoin': 'round' }),
        h('path', { d: 'M17 7h2v13h-2', stroke, 'stroke-width': 1.6, 'stroke-linejoin': 'round' }),
        h('path', { d: 'M8 9h5M8 13h5', stroke, 'stroke-width': 1.5, 'stroke-linecap': 'round' }))
    }

    function Field({ label, value, mono }) {
      if (!value) return null
      return h('div', { style: { marginTop: 6 } },
        h('div', { style: { color: TEXT.secondary, fontSize: '12px' } }, label),
        h('div', { style: { whiteSpace: 'pre-wrap', wordBreak: 'break-word', fontFamily: mono ? FONT.mono : undefined } }, value))
    }

    function RecordCard({ rec, open, onToggle, t }) {
      const color = SCOPE_COLOR[rec.scope] ?? SCOPE_COLOR.other
      const heading = h('div', { style: { display: 'flex', justifyContent: 'space-between', gap: 8, alignItems: 'baseline' } },
        h('span', { style: { fontWeight: 600 } }, rec.title),
        h('span', { style: { color: TEXT.secondary, fontSize: '12px', fontFamily: FONT.mono, flex: '0 0 auto' } }, `${rec.id} · ${rec.scope}${rec.project !== '*' ? ` · ${rec.project}` : ''}`))
      const brief = h('div', { style: { color: TEXT.secondary, fontSize: '12px', marginTop: 2 } }, `→ ${rec.fix}`)
      const details = open
        ? h('div', { onClick: e => e.stopPropagation(), style: { cursor: 'auto', marginTop: 8, borderTop: BORDER.subtle, paddingTop: 8 } },
          h(Field, { label: t('symptom'), value: rec.symptom }),
          h(Field, { label: t('rootCause'), value: rec.rootCause }),
          h(Field, { label: t('fix'), value: rec.fix }),
          rec.tags?.length ? h(Field, { label: t('tags'), value: rec.tags.join(', ') }) : null,
          rec.evidence?.length ? h(Field, { label: t('evidence'), value: rec.evidence.join('\n'), mono: true }) : null,
          rec.detect ? h(Field, { label: t('detect'), value: t('detectText', rec.detect.pattern) }) : null)
        : null
      const body = h('div', { style: { flex: 1, minWidth: 0 } }, heading, brief, details)
    return h('div', {
      style: { border: BORDER.subtle, borderRadius: 8, background: BG.layer1, padding: '9px 12px', cursor: 'pointer', marginBottom: 8, display: 'flex', gap: 9, alignItems: 'flex-start' },
    }, h('span', { style: { flex: '0 0 auto', marginTop: 3, width: 9, height: 9, borderRadius: '50%', background: color } }), body)
    }

    function makePage(t) {
      return function KnowledgePage() {
        const [records, setRecords] = useState([])
        const [stats, setStats] = useState(undefined)
        const [scopes, setScopes] = useState([])
        const [query, setQuery] = useState('')
        const [scope, setScope] = useState('')
        const [expanded, setExpanded] = useState({})
        const [error, setError] = useState(undefined)

        const load = useCallback(async (q, s) => {
          const params = new URLSearchParams()
          if (q.trim()) params.set('q', q.trim())
          if (s) params.set('scope', s)
          const suffix = params.toString() ? `?${params.toString()}` : ''
          try {
            const body = await getJson(`api/dsh-knowledge.list${suffix}`)
            setRecords(body.records ?? [])
            setStats(body.stats)
            setScopes(body.scopes ?? [])
            setError(undefined)
          } catch (e) {
            setError(String(e.message ?? e))
          }
        }, [])

        useEffect(() => {
          const timer = setTimeout(() => load(query, scope), 150)
          return () => clearTimeout(timer)
        }, [query, scope, load])

        const scopeButton = key => h('button', {
          type: 'button', onClick: () => setScope(key),
          style: {
            padding: '3px 10px', borderRadius: 999, fontSize: '12px', cursor: 'pointer',
            border: scope === key ? '1px solid var(--dsw-alias-brand-primary)' : BORDER.strong,
            background: scope === key ? 'var(--dsw-alias-bg-layer-2)' : BG.layer1,
            color: scope === key ? TEXT.primary : TEXT.secondary,
          },
        }, key === '' ? t('all') : key)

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
            h('span', { style: { color: TEXT.secondary, fontSize: '12px', fontFamily: FONT.mono } }, stats ? `${t('total')(stats.total)} · ${stats.withDetect} ${t('detect').toLowerCase()} · ${stats.path}` : '')),
          h('div', { style: { display: 'flex', gap: 8, alignItems: 'center', marginTop: 10, flexWrap: 'wrap' } },
            h('input', {
              type: 'search', value: query, placeholder: t('search'), autoFocus: true,
              onChange: e => setQuery(e.target.value),
              style: { flex: '1 1 240px', padding: '6px 10px', borderRadius: 6, border: BORDER.strong, background: BG.layer1, color: TEXT.primary, fontSize: FONT.size },
            }),
            h('button', { type: 'button', onClick: () => load(query, scope), style: { padding: '5px 12px', borderRadius: 6, border: BORDER.strong, background: BG.layer1, color: TEXT.primary, fontSize: FONT.size, cursor: 'pointer' } }, t('refresh')),
            scopes.length ? h('div', { style: { display: 'flex', gap: 6, flexWrap: 'wrap' } }, ['', ...scopes].map(scopeButton)) : null),
          error ? h('div', { role: 'alert', style: { marginTop: 8, color: 'var(--dsw-alias-state-error-primary)', fontSize: FONT.size } }, `${t('loadError')}: ${error}`) : null,
          h('div', { style: { color: TEXT.secondary, fontSize: '12px', marginTop: 8, borderBottom: BORDER.subtle, paddingBottom: 6 } }, t('addHint'))),
        h('div', { style: { flex: 1, overflow: 'auto', padding: '12px 20px 24px' } },
          records.length === 0 ? h('p', { style: { color: TEXT.secondary } }, t('empty')) : records.map(rec => h(RecordCard, {
            key: rec.id, rec, t, open: Boolean(expanded[rec.id]),
            onToggle: () => setExpanded(prev => ({ ...prev, [rec.id]: !prev[rec.id] })),
          }))))
      }
    }

    return {
      inject: ['slots', 'locale'],
      apply(ctx) {
        ctx.effect(() => {
          const disposers = []
          for (const [locale, dict] of [['en', STRINGS.en], ['zh', STRINGS.zh], ['zh-TW', STRINGS.zh]]) {
            try {
              disposers.push(ctx.locale.register('dsh-knowledge', locale, dict))
            } catch {
              // a locale id this Host does not list is simply not registered
            }
          }
          return () => disposers.forEach(d => d?.())
        })
        const translate = ctx.locale.bind('dsh-knowledge')
        const t = (key, ...args) => {
          const value = translate?.(key)
          const fallback = STRINGS.en[key]
          if (typeof value === 'function') return value(...args)
          if (typeof value === 'string' && value) return value
          return typeof fallback === 'function' ? fallback(...args) : (fallback ?? key)
        }

        function KnowledgePage() {
          const [, force] = useState(0)
          useEffect(() => ctx.locale.subscribe(() => force(n => n + 1)), [])
          return makePage(t)()
        }

        ctx.slots.inject('sidebar.panellist', () => ctx.slots.register(
          { name: 'sidebar.panellist', id: 'knowledge', order: 15, label: () => t('title') },
          PanelIcon,
        ))
        ctx.slots.inject('main', () => ctx.slots.register(
          { name: 'main', key: 'knowledge' },
          KnowledgePage,
        ))
      },
    }
  },
})
