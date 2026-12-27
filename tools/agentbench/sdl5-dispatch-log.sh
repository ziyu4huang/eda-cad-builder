#!/usr/bin/env bash
# tools/agentbench/sdl5-dispatch-log.sh <task> [attempt] — 派工那一刻記帳(主 session 派子代理「之前」跑)
#
#   做兩件事:waves.tsv 加一列(波次 / 派工時間 / 題),帳本加一列 <task> <attempt> redispatch(非終端列)。
#   redispatch 列的用意:sdl5-status 的「在飛」判定看「該題該次的最後一列」是否終端 — 重派一個有舊
#   transport-fail / ratelimit 列的題時,若只看「有沒有終端列」,它會永遠不出現在在飛清單(2026-12-23 實踩)。
#   WAVE=w12 可指定波次;沒給就沿用 waves.tsv 最後一列的波次。
#
# 升級閘(SDL8,2026-12-27;docs/self-improve-plan-v3.md §3 SDL8 ③「同題兩次 max-tokens 死亡 → 必升級,
#   不得第三次同模型」):該題在帳本已有 ≥ 2 列看起來是 max-tokens 的 transport-fail 列(註記含 max-tokens /
#   out of room / reasoning spiral / text-loop — 手寫歷史列字樣不一,與 sdl5-triage.py MT_NOTE_RE 同組字樣)
#   → 拒絕記帳(exit 3),什麼都不寫。要重派必須換更強的模型並以 ESCALATED=1 聲明(DSH 工具
#   eda_sdl5_dispatch_log 的 escalated: true)。配額 / 傳輸死亡不算(與模型能力無關)。
#
#   tools/agentbench/sdl5-dispatch-log.sh --selftest   # 正控 + 負控 ×4(暫存帳本 / waves / tasks;秒級)
# 環境變數(自檢用):LEDGER、WAVES、TASKS、ESCALATED。相容性:bash 3.2 + BSD awk(regex 一律字串形)。
cd "$(dirname "$0")/../.." || exit 2
MT_RE='max-tokens|max tokens|out of room|reasoning spiral|reasoning-spiral|text-loop'
mt_deaths() { # <task> → 帳本裡看起來是 max-tokens 的死亡列數
    [ -f "$LED" ] || { echo 0; return; }
    awk -F'\t' -v t="$1" -v re="$MT_RE" '$1==t && $3=="transport-fail" && tolower($9) ~ re {n++} END{print n+0}' "$LED"
}
selftest() {
    local tmp ok=0 bad=0
    tmp=$(mktemp -d "${TMPDIR:-/tmp}/dispatch-log.XXXXXX") || exit 2
    printf '%s\n' zz_dlog_a zz_dlog_b zz_dlog_c > "$tmp/tasks.txt"
    printf 'w99\t12-27 10:00\tzz_other\n' > "$tmp/waves.tsv"
    row() { printf '%s\t%s\t%s\t-\t-\t-\t-\t-\t%s\n' "$1" "$2" "$3" "$4" >> "$tmp/ledger.tsv"; }
    row zz_dlog_b a2 transport-fail "agent died: turn ended max-tokens (reasoning spiral)"
    row zz_dlog_b a2 redispatch "dispatched"
    row zz_dlog_b a2 transport-fail "max-tokens:text-loop x"
    row zz_dlog_c a2 ratelimit "QUOTA agent killed HTTP 429"
    row zz_dlog_c a2 redispatch "dispatched"
    row zz_dlog_c a2 ratelimit "QUOTA agent killed HTTP 429"
    t() { # <label> <want-rc> <task> <attempt> <env…>
        local label="$1" want="$2" task="$3" att="$4" before rc after
        shift 4
        before=$(cat "$tmp/ledger.tsv" "$tmp/waves.tsv" | wc -l | tr -d ' ')
        env LEDGER="$tmp/ledger.tsv" WAVES="$tmp/waves.tsv" TASKS="$tmp/tasks.txt" "$@" bash "$0" "$task" "$att" > "$tmp/out.txt" 2>&1; rc=$?
        after=$(cat "$tmp/ledger.tsv" "$tmp/waves.tsv" | wc -l | tr -d ' ')
        if [ "$rc" -eq "$want" ] && [ "$after" -eq $((before + (want == 0 ? 2 : 0))) ]; then
            echo "  PASS $label"; ok=$((ok + 1))
        else
            echo "  FAIL $label (rc=$rc want=$want; lines $before -> $after)"; sed 's/^/    /' "$tmp/out.txt"; bad=$((bad + 1))
        fi
    }
    t "正控:無死亡 → 記帳(waves + 帳本各一列)" 0 zz_dlog_a a1
    t "負控:2 列 max-tokens 死亡 → exit 3,不寫" 3 zz_dlog_b a2
    t "ESCALATED=1 → 放行並記帳" 0 zz_dlog_b a2 ESCALATED=1
    t "配額死亡 ×2 不算(與模型能力無關)" 0 zz_dlog_c a2
    t "不在 tasks.txt → exit 2,不寫" 2 zz_nope a1
    rm -rf "${tmp:?}"
    echo "dispatch-log selftest: $ok PASS / $bad FAIL"
    [ "$bad" -eq 0 ]
}
case "${1:-}" in
    --selftest) shift; selftest "$@"; exit $? ;;
    -h|--help)  sed -n '2,/^cd /p' "$0" | sed '$d'; exit 0 ;;
    "")         echo "用法: sdl5-dispatch-log.sh <task> [attempt] | --selftest" >&2; exit 2 ;;
esac
T="${1:?task}"; A="${2:-a1}"
LED="${LEDGER:-_builds/sdl5/ledger.tsv}"; WAVES="${WAVES:-_builds/sdl5/waves.tsv}"; TASKS="${TASKS:-_builds/sdl5/tasks.txt}"
grep -qx "$T" "$TASKS" || { echo "dispatch-log: $T 不在 tasks.txt" >&2; exit 2; }
deaths=$(mt_deaths "$T")
if [ "$deaths" -ge 2 ] && [ "${ESCALATED:-0}" != "1" ]; then
    echo "dispatch-log: 拒絕 $T/$A — 帳本已有 ${deaths} 列 max-tokens 死亡(SDL8 升級閘):同題兩次 max-tokens 死亡不得再同模型;改派更強的模型並以 ESCALATED=1(DSH eda_sdl5_dispatch_log escalated: true)聲明" >&2
    exit 3
fi
last=$(tail -n 1 "$WAVES" 2>/dev/null | cut -f1); W="${WAVE:-$last}"; [ -n "$W" ] || { echo "dispatch-log: waves.tsv 無波次可沿用,請給 WAVE=" >&2; exit 2; }
now=$(date '+%m-%d %H:%M')
printf '%s\t%s\t%s\n' "$W" "$now" "$T" >> "$WAVES"
[ -n "$(tail -c 1 "$LED" 2>/dev/null)" ] && printf '\n' >> "$LED"
printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$T" "$A" "redispatch" "-" "-" "-" "-" "-" "dispatched $(date +%H:%M) (wave $W)" >> "$LED"
echo "dispatch-log: $W $now $T/$A"
