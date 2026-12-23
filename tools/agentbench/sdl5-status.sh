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
    stray=$(git status --short | grep -vE 'tools/agentbench/(agent-prep|agent-collect|sdl5-status)\.sh' | grep -vE '^\?\? docs/benchmark-collect-plan\.md$|^ M AGENTS\.md$' | wc -l | tr -d ' ')
    if [ "$stray" = "0" ]; then echo "repo: clean(無 agent 越界;使用者 in-flight 的 AGENTS.md / benchmark-collect-plan.md 不計)"
    else echo "repo: $stray 個非預期變更 — 檢查 agent 越界:"; git status --short | grep -vE 'agent-prep|agent-collect|sdl5-status|benchmark-collect-plan|AGENTS\.md'; fi
    exit 0
fi

echo "== ledger ($(grep -c . "$LED") rows) =="
awk -F'\t' '$4=="PASS"{p++} $4=="FAIL"&&$5!="validity"{f++} $4=="FAIL"&&$5=="validity"{v++} $5=="compile-error"{c++} $5=="tb-fail"{t++} $5=="harness-error"{h++} $6=="LEAK"{l++} $3=="ratelimit"{r++} $3=="stall"{s++} $3=="transport-fail"{x++} END{printf "PASS %d | FAIL %d (validity %d / compile %d / tb-fail %d / harness-error %d) | LEAK %d | ratelimit %d stall %d transport %d\n", p, f, v, c, t, h, l, r, s, x}' "$LED"
echo "== tasks with a collected verdict: $(awk -F'\t' '$4=="PASS"||$4=="FAIL"{print $1}' "$LED" | sort -u | wc -l | tr -d ' ') / $(grep -c . "$TASKS") =="
echo "== in-flight workdirs (no DONE, no terminal row) =="
for d in _builds/sdl5/*/a*/; do
    t=$(basename "$(dirname "$d")"); a=$(basename "$d")
    [ -f "$d/DONE" ] && continue
    grep -qE "^$t	$a	([0-9]|ratelimit|transport-fail)" "$LED" && continue
    nf=$(find "$d/solution" -type f 2>/dev/null | wc -l | tr -d ' ')
    echo "  $t/$a files=$nf newest=$(find "$d" -type f -not -path '*/public/*' -newer "$d/BRIEF.md" 2>/dev/null | wc -l | tr -d ' ')"
done
echo "== next ${1:-3} to dispatch (no PASS yet) =="
awk -F'\t' '$4=="PASS"{print $1}' "$LED" | sort -u > /tmp/sdl5-done.txt
grep -vxFxf /tmp/sdl5-done.txt "$TASKS" | head -n "${1:-3}"
