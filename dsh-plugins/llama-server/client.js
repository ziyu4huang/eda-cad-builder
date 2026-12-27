// @local/llama-server — browser half: the `llama-server` main panel (live state, load/stop,
// keep-loaded, idle timeout, reload, events, tuning ledger), its sidebar.panellist entry and a
// live status pill at the sidebar foot (sidebar.footer.action). Data comes only from the
// authenticated Fetch routes the Host half registers; the daemon owns the real state.

window.__ModuleLoader__.load({
  id: '@local/llama-server',
  factory(require) {
    const React = require('react')
    const { useState, useEffect } = React
    const h = React.createElement

    const STRINGS = {
      en: {
        title: 'llama-server backend', subtitle: 'Local llama.cpp route (llamacpp / qwen4-gguf), supervised by llama-srvd',
        load: 'Load now', stop: 'Stop & release memory', keepLoaded: 'Keep loaded (never idle-unload)', wakeAuto: 'Wake automatically on a request',
        reload: 'Reload config & restart', idleTimeout: 'Idle timeout', events: 'Daemon events', ledger: 'Tuning ledger',
        ready: 'ready', loading: 'loading', stopping: 'stopping', unloaded: 'RAM released', held: 'stopped by you',
        unreachable: 'llama-srvd is not reachable. Install the launchd agent: dsh-plugins/llama-server/bin/install.sh',
        idle: 'idle', memFree: 'mem free', inFlight: 'in-flight', coldStart: 'cold start', flags: 'flags', up: 'up',
        gen: 'gen', prompt: 'prompt', lastCtx: 'last ctx', unloadedCount: 'unloaded',
        hint: 'The model loads on the first request (~3 s warm) and is unloaded after the idle timeout unless pinned. A manual stop holds it unloaded (requests get a 503) until you load it again.',
        never: 'never', minutes: 'min', hours: 'h', emptyLedger: 'No benchmark candidates recorded yet.',
      },
      zh: {
        title: 'llama-server 後端', subtitle: '本機 llama.cpp 路由(llamacpp / qwen4-gguf),由 llama-srvd 看管',
        load: '立即載入', stop: '停止並釋放記憶體', keepLoaded: '保持載入(不閒置卸載)', wakeAuto: '請求進來時自動喚醒',
        reload: '重讀設定並重啟', idleTimeout: '閒置逾時', events: '守護程式事件', ledger: '調校帳本',
        ready: '就緒', loading: '載入中', stopping: '停止中', unloaded: '記憶體已釋放', held: '已手動停止',
        unreachable: '連不到 llama-srvd。請安裝 launchd agent:dsh-plugins/llama-server/bin/install.sh',
        idle: '閒置', memFree: '可用記憶體', inFlight: '進行中', coldStart: '冷啟動', flags: '旗標', up: '運行',
        gen: '生成', prompt: '提示', lastCtx: '最近上下文', unloadedCount: '卸載次數',
        hint: '模型在第一個請求時載入(暖啟約 3 秒),閒置逾時後卸載,除非釘選。手動停止會保持卸載(請求回 503),直到再次載入。',
        never: '永不', minutes: '分', hours: '小時', emptyLedger: '尚無基準測試候選記錄。',
      },
    }

    const COLOR = { ok: 'var(--dsw-alias-state-success-primary)', warn: 'var(--dsw-alias-state-warn-primary)', err: 'var(--dsw-alias-state-error-primary)', idle: 'var(--dsw-alias-state-idle-primary)', brand: 'var(--dsw-alias-brand-primary)' }
    const TEXT = { primary: 'var(--dsw-alias-label-primary)', secondary: 'var(--dsw-alias-label-secondary)' }
    const BG = { base: 'var(--dsw-alias-bg-base)', layer1: 'var(--dsw-alias-bg-layer-1)', layer2: 'var(--dsw-alias-bg-layer-2)' }
    const BORDER = { subtle: '1px solid var(--dsw-alias-border-l1)' }
    const FONT = { size: '13px', mono: 'ui-monospace, SFMono-Regular, Menlo, monospace' }

    // ---- shared live store (one poller for every mounted view) ----
    const store = { snap: null, error: null, listeners: new Set(), timer: null, busy: false }
    function emit() { for (const l of store.listeners) l() }
    async function poll() {
      try {
        const r = await fetch('api/llama-server.status', { credentials: 'same-origin', headers: { accept: 'application/json' } })
        const j = await r.json()
        if (!r.ok) throw new Error(j?.error ?? `HTTP ${r.status}`)
        store.snap = j; store.error = null
      } catch (e) { store.error = String(e?.message ?? e) }
      emit()
    }
    async function control(action, extra = {}) {
      store.busy = true; emit()
      try {
        const r = await fetch('api/llama-server.control', { method: 'POST', credentials: 'same-origin', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ action, ...extra }) })
        const j = await r.json()
        if (!r.ok) throw new Error(j?.error ?? `HTTP ${r.status}`)
        store.snap = j; store.error = null
      } catch (e) { store.error = String(e?.message ?? e) }
      store.busy = false; emit()
    }
    function subscribe(fn) {
      store.listeners.add(fn)
      if (!store.timer) { poll(); store.timer = setInterval(poll, 5000) }
      return () => { store.listeners.delete(fn); if (store.listeners.size === 0 && store.timer) { clearInterval(store.timer); store.timer = null } }
    }
    function useStore() { const [, force] = useState(0); useEffect(() => subscribe(() => force(n => n + 1)), []); return store }

    function stateColor(s) { return !s ? COLOR.err : s.state === 'ready' ? COLOR.ok : s.state === 'loading' ? COLOR.warn : COLOR.idle }
    function pillText(s) {
      if (!s) return ' ✕'
      if (s.state === 'ready') return ` ${(s.rssMB / 1024).toFixed(0)}G${s.tg && (s.upSec ?? 0) < 900 ? ` · ${Math.round(s.tg)}t/s` : ''}${s.pinned ? ' 📌' : ''}`
      if (s.state === 'loading') return ' ⏳'
      return s.hold ? ' ⏸' : ' 💤'
    }

    function PanelIcon({ size = 20, active = false }) {
      const stroke = active ? COLOR.brand : TEXT.secondary
      return h('svg', { width: size, height: size, viewBox: '0 0 24 24', fill: 'none', 'aria-hidden': true },
        h('rect', { x: 3, y: 5, width: 18, height: 14, rx: 3, stroke, 'stroke-width': 1.6 }),
        h('path', { d: 'M7 9h10M7 12h10M7 15h6', stroke, 'stroke-width': 1.6, 'stroke-linecap': 'round' }),
        h('circle', { cx: 17.5, cy: 15, r: 1.2, fill: stroke }))
    }

    function StatusPill({ onClick }) {
      const st = useStore()
      const s = st.snap?.status
      return h('div', { role: 'button', tabIndex: 0, title: s ? `${s.conf?.alias ?? 'llama-server'} · ${s.state}` : st.error ?? '', onClick, onKeyDown: e => { if (e.key === 'Enter') onClick?.() },
        style: { display: 'inline-flex', alignItems: 'center', gap: 6, padding: '2px 8px', borderRadius: 999, border: BORDER.subtle, background: BG.layer1, fontSize: '12px', color: TEXT.primary, fontFamily: FONT.mono, cursor: 'pointer', whiteSpace: 'nowrap' } },
        h('span', { 'aria-hidden': true, style: { width: 8, height: 8, borderRadius: '50%', background: stateColor(s), flex: '0 0 auto' } }),
        h(PanelIcon, { size: 14, active: s?.state === 'ready' }),
        pillText(s))
    }

    function Button({ onClick, disabled, children, primary }) {
      return h('button', { type: 'button', onClick, disabled,
        style: { padding: '5px 11px', borderRadius: 8, border: BORDER.subtle, background: primary ? COLOR.brand : BG.layer2, color: primary ? '#fff' : TEXT.primary, fontSize: FONT.size, cursor: disabled ? 'default' : 'pointer', opacity: disabled ? 0.55 : 1 } }, children)
    }

    function kv(label, value) { return h('div', { style: { display: 'flex', gap: 8, fontSize: FONT.size, padding: '3px 0' } }, h('span', { style: { color: TEXT.secondary, minWidth: 110 } }, label), h('span', { style: { fontFamily: FONT.mono, color: TEXT.primary, wordBreak: 'break-all' } }, String(value))) }

    function makeServerPage(t) {
      return () => {
        const st = useStore()
        const s = st.snap?.status
        const [tab, setTab] = useState('status')
        const ledger = st.snap?.ledger
        const idleOptions = [5, 15, 30, 60, 120, 240, 100000]
        const fmtIdle = m => m >= 100000 ? t('never') : m >= 60 && m % 60 === 0 ? `${m / 60} ${t('hours')}` : `${m} ${t('minutes')}`
        return h('div', { style: { padding: 18, overflow: 'auto', height: '100%', color: TEXT.primary, fontSize: FONT.size } },
          h('div', { style: { display: 'flex', alignItems: 'center', gap: 10 } },
            h(PanelIcon, { size: 22, active: true }),
            h('div', { style: { fontSize: 17, fontWeight: 600 } }, t('title')),
            h(StatusPill, {})),
          h('div', { style: { color: TEXT.secondary, margin: '4px 0 14px' } }, t('subtitle')),
          !s ? h('div', { role: 'alert', style: { padding: 12, border: `1px solid ${COLOR.err}`, borderRadius: 8, color: COLOR.err } }, st.error || t('unreachable')) : h('div', {},
            h('div', { style: { display: 'flex', flexWrap: 'wrap', gap: 8, marginBottom: 12 } },
              h(Button, { primary: s.state !== 'ready', disabled: st.busy || s.state !== 'unloaded', onClick: () => control('load') }, t('load')),
              h(Button, { disabled: st.busy || s.state !== 'ready', onClick: () => control('stop') }, t('stop')),
              h(Button, { disabled: st.busy, onClick: () => control('pin', { pinned: !s.pinned }) }, `${s.pinned ? '✓ ' : ''}${t('keepLoaded')}`),
              h(Button, { disabled: st.busy, onClick: () => control('auto', { hold: !s.hold }) }, `${s.hold ? '' : '✓ '}${t('wakeAuto')}`),
              h(Button, { disabled: st.busy, onClick: () => control('reload') }, t('reload')),
              h('label', { style: { display: 'inline-flex', alignItems: 'center', gap: 6, marginLeft: 'auto' } }, `${t('idleTimeout')}:`,
                h('select', { value: String(s.idleMinSetting ?? 30), disabled: st.busy, onChange: e => control('config', { idleMin: Number(e.target.value) }), style: { padding: '4px 6px', borderRadius: 6, border: BORDER.subtle, background: BG.layer2, color: TEXT.primary } },
                  idleOptions.map(m => h('option', { key: m, value: String(m) }, fmtIdle(m)))))),
            h('div', { style: { display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(260px, 1fr))', gap: 12 } },
              h('div', { style: { padding: 12, border: BORDER.subtle, borderRadius: 10, background: BG.layer1 } },
                kv(t('ready') + ' / ' + t('unloaded'), `${s.state}${s.hold && s.state !== 'ready' ? ` (${t('held')})` : ''}${s.pinned ? ' 📌' : ''}`),
                kv('RAM', s.state === 'ready' ? `${(s.rssMB / 1024).toFixed(1)} GB` : '—'),
                kv(t('gen') + ' / ' + t('prompt'), `${s.tg ? `${Math.round(s.tg)} tok/s` : '—'} / ${s.pp ? `${Math.round(s.pp)} tok/s` : '—'}`),
                kv(t('lastCtx'), s.lastCtxTokens ? `${s.lastCtxTokens} tokens` : '—'),
                kv(t('coldStart'), s.coldStartSec != null ? `${s.coldStartSec} s` : '—'),
                kv(t('up') + ' / ' + t('inFlight'), `${Math.floor((s.upSec ?? 0) / 60)} min / ${s.inFlight}`)),
              h('div', { style: { padding: 12, border: BORDER.subtle, borderRadius: 10, background: BG.layer1 } },
                kv(t('idle'), `${s.idleMin} / ${s.idleThresholdMin} min`),
                kv(t('memFree'), `${s.memFreePct ?? '?'}%`),
                kv(t('unloadedCount'), s.unloadCount),
                kv(t('flags'), s.conf?.extraFlags ?? '—'),
                kv('ctx / parallel', `${s.conf?.ctx ?? '—'} / ${s.conf?.parallel ?? '—'}`),
                kv('mmproj', s.conf?.mmproj ? 'yes' : 'no'),
                s.loadError ? kv('⚠️', s.loadError) : null)),
            h('div', { style: { color: TEXT.secondary, margin: '10px 0' } }, t('hint')),
            h('div', { style: { display: 'flex', gap: 14, borderBottom: BORDER.subtle, marginBottom: 10 } },
              ['status', 'events', 'ledger'].map(k => h('div', { key: k, role: 'tab', 'aria-selected': tab === k, onClick: () => setTab(k), style: { padding: '6px 2px', cursor: 'pointer', borderBottom: tab === k ? `2px solid ${COLOR.brand}` : '2px solid transparent', color: tab === k ? TEXT.primary : TEXT.secondary } }, t(k)))),
            tab === 'events' ? h('pre', { style: { margin: 0, padding: 10, background: BG.layer2, borderRadius: 8, fontSize: '12px', fontFamily: FONT.mono, whiteSpace: 'pre-wrap' } }, (st.snap.events ?? []).join('\n') || '—') : null,
            tab === 'ledger' ? h(LedgerTable, { ledger, t }) : null))
      }
    }

    const LEDGER_COLS = ['ts', 'name', 'goal', 'verdict', 'promoted', 'tg256', 'tg32k', 'pp32k', 'reuse_ms', 'par2', 'quality', 'rss_mb', 'flags']
    function LedgerTable({ ledger, t }) {
      if (!ledger || !ledger.rows.length) return h('div', { style: { color: TEXT.secondary } }, t('emptyLedger'))
      const cellStyle = (extra = {}) => ({ padding: '4px 8px', borderBottom: BORDER.subtle, color: TEXT.primary, ...extra })
      const verdictColor = v => (v === 'PASS' ? COLOR.ok : v === 'NEUTRAL' ? COLOR.warn : COLOR.err)
      return h('table', { style: { borderCollapse: 'collapse', width: '100%', fontSize: '12px', fontFamily: FONT.mono } },
        h('thead', null, h('tr', null, LEDGER_COLS.map(c => h('th', { key: c, style: cellStyle({ color: TEXT.secondary, textAlign: 'left' }) }, c)))),
        h('tbody', null, ledger.rows.slice().reverse().map((r, i) => {
          const promoted = r.promoted === 'yes'
          return h('tr', { key: i, style: { opacity: promoted ? 1 : 0.8 } }, LEDGER_COLS.map(c => h('td', {
            key: c,
            style: cellStyle(c === 'verdict' ? { color: verdictColor(r.verdict) } : c === 'name' && promoted ? { fontWeight: 600 } : {}),
          }, c === 'ts' ? String(r.ts).slice(5, 16).replace('T', ' ') : r[c])))
        })))
    }

    return {
      inject: ['slots', 'locale'],
      apply(ctx) {
        let translate
        ctx.effect(() => {
          const disposers = []
          for (const [locale, dict] of [['en', STRINGS.en], ['zh', STRINGS.zh], ['zh-TW', STRINGS.zh]]) {
            try { disposers.push(ctx.locale.register('llama-server', locale, dict)) } catch { /* a locale id this Host does not list is simply not registered */ }
          }
          return () => disposers.forEach(d => d?.())
        })
        translate = ctx.locale.bind('llama-server')
        const t = key => { const v = translate?.(key); return typeof v === 'string' && v ? v : (STRINGS.en[key] ?? key) }

        function useLocale() { const [, force] = useState(0); useEffect(() => ctx.locale.subscribe(() => force(n => n + 1)), []) }
        const ServerPage = () => { useLocale(); return makeServerPage(t)() }

        ctx.slots.inject('sidebar.footer.action', () => ctx.slots.register(
          { name: 'sidebar.footer.action', id: 'llama-server', order: 5, label: () => t('title') },
          StatusPill,
        ))
        ctx.slots.inject('sidebar.panellist', () => ctx.slots.register(
          { name: 'sidebar.panellist', id: 'llama-server', order: 19, label: () => t('title') },
          PanelIcon,
        ))
        ctx.slots.inject('main', () => ctx.slots.register(
          { name: 'main', key: 'llama-server' },
          ServerPage,
        ))
      },
    }
  },
})
