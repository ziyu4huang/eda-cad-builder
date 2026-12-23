#!/usr/bin/env bash
# tools/agentbench/sdl5-status.sh — SDL5 agent sweep 的狀態 / 收案(一句話;每波一道指令)
#   tools/agentbench/sdl5-status.sh [n]     帳本聚合 + 各題在飛狀態 + 接下來 n 個要派的題(預設 3)
#   tools/agentbench/sdl5-status.sh collect 收案所有「有 DONE、還沒有驗證列」的工作目錄,並檢查 repo 越界
cd "$(dirname "$0")/../.." || exit 2
LED=_builds/sdl5/ledger.tsv; TASKS=_builds/sdl5/tasks.txt

if [ "${1:-}" = "collect" ]; then
    for d in _builds/sdl5/*/a*/; do
        t=$(basename "$(dirname "$d")"); a=$(basename "$d")
        [ -f "$d/DONE" ] || continue
        grep -qE "^$t	$a	([0-9]|ratelimit|transport-fail)" "$LED" && continue
        tools/agentbench/agent-collect.sh "tools/agentbench/taskpack/cvdp/$t" "$d" sdl5 "$LED" "$a"
    done
    # 使用者平行工作的檔案(2026-12-23 實證:AGENTS.md、benchmark-collect-plan.md、tests/i2c/ 設計草稿)不計越界;
    # runner 自己的工具(agent-prep / agent-collect / sdl5-status / sdl5-reverify)也不計 — 主 session 的編輯走 commit。
    USER_WIP='^ M AGENTS\.md$|^\?\? docs/benchmark-collect-plan\.md$|^\?\? tests/i2c/$'
    stray=$(git status --short | grep -vE 'tools/agentbench/(agent-prep|agent-collect|sdl5-status|sdl5-reverify)\.sh' | grep -vE "$USER_WIP" | wc -l | tr -d ' ')
    if [ "$stray" = "0" ]; then echo "repo: clean(無 agent 越界;使用者 in-flight 的 AGENTS.md / benchmark-collect-plan.md / tests/i2c/ 不計)"
    else echo "repo: $stray 個非預期變更 — 檢查 agent 越界:"; git status --short | grep -vE 'agent-prep|agent-collect|sdl5-status|sdl5-reverify' | grep -vE "$USER_WIP"; fi
    exit 0
fi

echo "== ledger ($(grep -c . "$LED") rows) =="
# 429 兩種面貌要分開(L0069):note 含「QUOTA」= 配額視窗耗盡(全部 agent 同時死 → 停派等視窗);其餘 = 並發 429(降並發即解)
awk -F'\t' '$4=="PASS"{p++} $4=="FAIL"&&$5!="validity"{f++} $4=="FAIL"&&$5=="validity"{v++} $5=="compile-error"{c++} $5=="tb-fail"{t++} $5=="harness-error"{h++} $6=="LEAK"{l++} $3=="ratelimit"{r++; if($9~/QUOTA/)q++} $3=="stall"{s++} $3=="transport-fail"{x++} END{printf "PASS %d | FAIL %d (validity %d / compile %d / tb-fail %d / harness-error %d) | LEAK %d | ratelimit %d (quota %d / concurrent %d) stall %d transport %d\n", p, f, v, c, t, h, l, r, q, r-q, s, x}' "$LED"
echo "== tasks with a collected verdict: $(awk -F'\t' '$4=="PASS"||$4=="FAIL"{print $1}' "$LED" | sort -u | wc -l | tr -d ' ') / $(grep -c . "$TASKS") =="
echo "== in-flight workdirs (no DONE, no terminal row) =="
# waves.tsv = 派工日誌(wave / 'MM-DD HH:MM' / task);a1 目錄存在但沒有「晚於 BRIEF.md」的派工列 = 只備好未派(staged)
for d in _builds/sdl5/*/a*/; do
    t=$(basename "$(dirname "$d")"); a=$(basename "$d")
    [ -f "$d/DONE" ] && continue
    grep -qE "^$t	$a	([0-9]|ratelimit|transport-fail)" "$LED" && continue
    bm=$(stat -f '%Sm' -t '%m-%d %H:%M' "$d/BRIEF.md" 2>/dev/null || echo "")
    if awk -F'\t' -v t="$t" -v bm="$bm" '$3==t && $2>=bm{f=1} END{exit !f}' _builds/sdl5/waves.tsv 2>/dev/null; then st=dispatched; else st="STAGED(not dispatched)"; fi
    nf=$(find "$d/solution" -type f 2>/dev/null | wc -l | tr -d ' ')
    nw=$(find "$d" -type f -not -path '*/public/*' -newer "$d/BRIEF.md" 2>/dev/null | wc -l | tr -d ' ')
    sc=$([ -f "$d/selfcheck.jsonl" ] && wc -l < "$d/selfcheck.jsonl" | tr -d ' ' || echo 0)
    # idle_min = 距 agent 最後一次寫檔的分鐘數(L0070:harness 可能 3 小時後才報死亡,不能只等通知)
    last=$(find "$d" -type f -not -path '*/public/*' -not -name BRIEF.md 2>/dev/null -exec stat -f '%m' {} + | sort -n | tail -n 1)
    idle=$([ -n "$last" ] && echo $(( ( $(date +%s) - last ) / 60 )) || echo "-")
    echo "  $t/$a $st solution_files=$nf agent_wrote=$nw selfchecks=$sc idle_min=$idle"
done
echo "== next ${1:-3} to dispatch (no PASS yet; [staged] = 工作目錄已備好; dead = 傳輸 / 429 死亡次數) =="
awk -F'\t' '$4=="PASS"{print $1}' "$LED" | sort -u > /tmp/sdl5-done.txt
grep -vxFxf /tmp/sdl5-done.txt "$TASKS" | head -n "${1:-3}" | while read -r t; do
    bm=$(stat -f '%Sm' -t '%m-%d %H:%M' "_builds/sdl5/$t/a1/BRIEF.md" 2>/dev/null || echo "")
    if [ -n "$bm" ] && ! awk -F'\t' -v t="$t" -v bm="$bm" '$3==t && $2>=bm{f=1} END{exit !f}' _builds/sdl5/waves.tsv 2>/dev/null; then s=staged
    else s="dead=$(awk -F'\t' -v t="$t" '$1==t && ($3=="ratelimit"||$3=="transport-fail")' "$LED" | wc -l | tr -d ' ') fail=$(awk -F'\t' -v t="$t" '$1==t && $4=="FAIL"' "$LED" | wc -l | tr -d ' ')"; fi
    echo "  $t [$s]"
done
