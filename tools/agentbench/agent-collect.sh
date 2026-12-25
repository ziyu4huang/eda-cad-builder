#!/usr/bin/env bash
# tools/agentbench/agent-collect.sh — 收案一次 agent 嘗試:驗證 + 洩漏稽核 + 回饋包 + 帳本(SDL5)
#
#   tools/agentbench/agent-collect.sh <pack> <workdir> <run-name> <ledger.tsv> [attempt-label]
#
# 做什麼(主 session 的收案步驟;agent 回報不是結論):
#   1. ab.py verify <pack> <workdir>/solution --agent <run>/<attempt> → result.json(overall + class)
#   2. 洩漏稽核:ab.py check --strict-no-public --roots <pack> --targets <workdir>/solution
#      (交付裡出現任何私有識別字 = 標記;契約 top 名 / 公開 starter 的 module 名不算 — 2026-12-23 SDL5 L0071)
#   3. FAIL 時產回饋包 feedback.md(assert 級、帶失敗情境)供下一輪
#   4. 帳本一行:task attempt verify_rc verdict class leak done secs note
# 判定一律寫檔再讀;相容性:bash 3.2。
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 2
source builder/common.sh
set +e
export PATH="$STAGE_ROOT/bin:$PATH"
PACK="${1:?pack}"; W="${2:?workdir}"; RUN="${3:?run}"; LEDGER="${4:?ledger.tsv}"; ATT="${5:-a1}"
# 收案前提:交付已落盤(DONE 在)。對還在跑的 agent 收案 = 寫進一列假的 FAIL / validity(2026-12-23 自踩兩次);
# 要對未完成的目錄強制收案,明給 --allow-unfinished。
case "${1:-}" in --allow-unfinished) shift ;; esac
ALLOW_UNFIN="${ALLOW_UNFIN:-0}"
TASK="${PACK##*/}"; RES="_builds/$RUN/results"
# 同一題同一次不收第二次(2026-12-24 自踩:sdl5-status collect 掃描已收案,接著手動再收一次 → 帳本兩列、PASS 多算 1)。
# 要重收(量測管線改版後的 re-collect)明給 ALLOW_RECOLLECT=1。
if [ "${ALLOW_RECOLLECT:-0}" != "1" ] && grep -qE "^${TASK}	${ATT}	[0-9]+	(PASS|FAIL)" "$LEDGER" 2>/dev/null; then
    echo "collect: $TASK/$ATT 帳本已有判定列 — 拒絕重複收案(要強制:ALLOW_RECOLLECT=1)"; exit 4
fi
t0=$(date +%s)
out="$(bash -c 'source builder/common.sh; export PATH="$STAGE_ROOT/bin:$PATH"; python3 tools/agentbench/ab.py verify "$1" "$2/solution" --agent "$3/$4" --results "$5" --notes "$4"' _ "$PACK" "$W" "$RUN" "$ATT" "$RES" 2>&1)"; vrc=$?
printf '%s\n' "$out" > "$W/verify.log"
rj="$(ls -t "$RES"/*/"$TASK"/"$RUN"/"$ATT"/*/result.json 2>/dev/null | head -1)"
verdict="no-result"; cls="-"
if [ -n "$rj" ]; then
    # class 以 result.json 頂層 class 為準(ab.py classify_result = 各 verifier 中最差者);多 verifier 的題
    # 不能取 metrics[0].class — 2026-12-24 gaussian_rounding_div_0022:cocotb2 pass、cid007-synth timeout,
    # 舊寫法把 FAIL 記成 class=pass(L0085)。
    read -r verdict cls <<< "$(python3 - "$rj" <<'PY'
import json, sys
r = json.load(open(sys.argv[1]))
ms = r.get('metrics') or []
cls = r.get('class') or (ms[0].get('class', '-') if ms else ('validity' if r.get('overall') == 'FAIL' else '-'))
print(r.get('overall', '?'), cls)
PY
)"
fi
leak="clean"; python3 tools/agentbench/ab.py check --strict-no-public --roots "$PACK" --targets "$W/solution" > "$W/leak.log" 2>&1 || leak="LEAK"
if [ ! -f "$W/DONE" ] && [ "$ALLOW_UNFIN" != "1" ]; then
    echo "collect: $W 沒有 DONE — agent 可能還在跑;拒絕收案(要強制:ALLOW_UNFIN=1)"; exit 3
fi
done="no"; [ -f "$W/DONE" ] && done="yes"
if [ "$verdict" = "FAIL" ] && [ -n "$rj" ]; then python3 tools/agentbench/ab.py feedback "$PACK" "$(dirname "$rj")" --level assert --out "$W/feedback.md" > "$W/feedback.log" 2>&1 || echo "feedback 產生失敗(見 $W/feedback.log)" >&2; fi
nfiles=$(find "$W/solution" -type f 2>/dev/null | wc -l | tr -d ' ')
printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$TASK" "$ATT" "$vrc" "$verdict" "$cls" "$leak" "$done" "$(( $(date +%s) - t0 ))" "files=$nfiles" >> "$LEDGER"
echo "$TASK $ATT: verify_rc=$vrc verdict=$verdict class=$cls leak=$leak done=$done files=$nfiles"
