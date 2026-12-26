#!/usr/bin/env bash
# tools/agentbench/sdl5-ledger-row.sh — 寫 SDL5 帳本的非判定列(死亡 / 註記),欄位數由腳本保證
#
#   tools/agentbench/sdl5-ledger-row.sh <task> <attempt> <kind> <note>   寫一列(恰 9 欄)
#       kind ∈ ratelimit | transport-fail | stall — 與 sdl5-status.sh 的終端 / 在飛判定一致:
#       ratelimit / transport-fail = 已終端(死亡列);stall = 註記(仍算在飛)
#       判定列(PASS/FAIL)由 agent-collect.sh 寫,這裡不代寫。
#   tools/agentbench/sdl5-ledger-row.sh --check [ledger]                檢查整本帳本:每列恰 9 欄、第 3 欄 kind 合法;異常 rc=1
#   tools/agentbench/sdl5-ledger-row.sh --selftest                       正控(寫入 9 欄且 --check 綠)+ 負控 ×2(壞 kind 拒寫;10 欄列被 --check 抓到)
#
# 2026-12-26 實踩(L0088):用手寫 printf 寫死亡列,格式 9 個 %s 卻給了 10 個參數(多打兩個 -),printf 把多出
# 的參數循環印成第二列;同一 session 連犯三次,而 sdl5-status.sh 的 class 分布以欄位位置取值,欄位數錯的列
# 會被靜默算錯。寫列一律走本腳本;sdl5-status.sh 開頭跑 --check 把關。相容性:bash 3.2 + BSD awk。
set -u
cd "$(dirname "$0")/../.." || exit 2
LED="${LEDGER:-_builds/sdl5/ledger.tsv}"
TASKS="${TASKS:-_builds/sdl5/tasks.txt}"

check_ledger() {
    local f="${1:-$LED}" bad=0
    [ -f "$f" ] || { echo "sdl5-ledger-row: 帳本 $f 不存在" >&2; return 1; }
    while IFS= read -r line; do
        [ -n "$line" ] || continue
        n=$(printf '%s\n' "$line" | awk -F'\t' '{print NF}')
        k=$(printf '%s\n' "$line" | awk -F'\t' '{print $3}')
        if [ "$n" != "9" ]; then
            echo "  欄位數 $n(應為 9):$(printf '%s\n' "$line" | cut -c1-100)" >&2; bad=$((bad + 1))
        elif ! printf '%s\n' "$k" | grep -qE '^([0-9]+|ratelimit|transport-fail|stall|redispatch)$'; then
            echo "  kind 不合法($k):$(printf '%s\n' "$line" | cut -c1-100)" >&2; bad=$((bad + 1))
        fi
    done < "$f"
    [ "$bad" -eq 0 ] || { echo "sdl5-ledger-row: $f 有 $bad 列異常" >&2; return 1; }
    return 0
}

case "${1:-}" in
    --check)
        check_ledger "${2:-$LED}" && echo "sdl5-ledger-row: $LED 每列 9 欄、kind 合法"
        exit $?
        ;;
    --selftest)
        tmp="$(mktemp)"; cp "$LED" "$tmp"; before=$(awk -F'\t' 'END{print NR}' "$LED")
        fail=0
        # 正控:寫一列 → 9 欄、kind transport-fail、--check 綠
        LEDGER="$tmp" TASKS="$TASKS" "$0" cvdp_copilot_icache_controller_0001 a2 transport-fail "selftest positive row $(date +%s)" >/dev/null; rc=$?
        last=$(tail -1 "$tmp"); n=$(printf '%s\n' "$last" | awk -F'\t' '{print NF}')
        if [ "$rc" -eq 0 ] && [ "$n" = "9" ] && printf '%s\n' "$last" | awk -F'\t' '{exit !($1=="cvdp_copilot_icache_controller_0001" && $2=="a2" && $3=="transport-fail" && $4=="-" && $9 ~ /^selftest positive/)}' \
           && check_ledger "$tmp" 2>/dev/null; then echo "  PASS 正控:寫入 9 欄且 --check 綠"; else echo "  FAIL 正控:rc=$rc NF=$n last=$last"; fail=1; fi
        # 負控 1:kind 不合法 → 拒寫(rc=2)、帳本不變
        rows=$(awk 'END{print NR}' "$tmp")
        LEDGER="$tmp" "$0" cvdp_copilot_icache_controller_0001 a2 death "negative" >/dev/null 2>&1; rc=$?
        if [ "$rc" -eq 2 ] && [ "$(awk 'END{print NR}' "$tmp")" = "$rows" ]; then echo "  PASS 負控1:壞 kind 拒寫(rc=2)"; else echo "  FAIL 負控1:rc=$rc"; fail=1; fi
        # 負控 2:塞一列 10 欄 → --check 紅(rc=1)
        printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' cvdp_copilot_x a2 transport-fail - - - - - - "10-field negative row" >> "$tmp"
        if check_ledger "$tmp" 2>/dev/null; then echo "  FAIL 負控2:10 欄列沒被 --check 抓到"; fail=1; else echo "  PASS 負控2:10 欄列被 --check 抓到(rc=1)"; fi
        # 負控 3:不在 tasks.txt 的題 → 拒寫
        LEDGER="$tmp" "$0" not_a_taskpack a2 transport-fail "negative" >/dev/null 2>&1; rc=$?
        if [ "$rc" -eq 2 ]; then echo "  PASS 負控3:不在 tasks.txt 的題拒寫(rc=2)"; else echo "  FAIL 負控3:rc=$rc"; fail=1; fi
        rm -f "$tmp"
        [ "$fail" -eq 0 ] && { echo "sdl5-ledger-row selftest: PASS (1 正控 + 3 負控)"; exit 0; }
        echo "sdl5-ledger-row selftest: FAIL" >&2; exit 1
        ;;
    -h|--help)
        sed -n '2,/^set -u/p' "$0" | sed '$d'; exit 0
        ;;
esac

T="${1:?task}"; A="${2:?attempt}"; K="${3:?kind}"; NOTE="${4:?note}"
grep -qx "$T" "$TASKS" 2>/dev/null || { echo "sdl5-ledger-row: $T 不在 $TASKS" >&2; exit 2; }
case "$K" in ratelimit|transport-fail|stall) ;; *) echo "sdl5-ledger-row: kind 必須是 ratelimit | transport-fail | stall(得到 $K)" >&2; exit 2 ;; esac
case "$NOTE" in *$'\t'*) echo "sdl5-ledger-row: note 不可含 tab" >&2; exit 2 ;; esac
[ -f "$LED" ] || { echo "sdl5-ledger-row: 帳本 $LED 不存在" >&2; exit 2; }
[ -n "$(tail -c 1 "$LED")" ] && printf '\n' >> "$LED"
# 恰 9 個參數對 9 個 %s — 這一行就是本腳本存在的理由(L0088)
printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$T" "$A" "$K" - - - - - "$NOTE" >> "$LED"
last=$(tail -1 "$LED"); n=$(printf '%s\n' "$last" | awk -F'\t' '{print NF}')
if [ "$n" != "9" ]; then echo "sdl5-ledger-row: 寫入後欄位數 $n ≠ 9,移除該列" >&2; sed -i '' -e '$d' "$LED"; exit 1; fi
echo "sdl5-ledger-row: $T/$A $K 寫入(9 欄)"
