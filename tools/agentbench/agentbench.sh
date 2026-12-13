#!/usr/bin/env bash
# agentbench.sh — agent 評測 harness 入口(E1/AB1 骨架)。
# 用法:
#   tools/agentbench/agentbench.sh verify <taskpack> <solution> --agent <name>
#   tools/agentbench/agentbench.sh run   <taskpack> --cmd '...' --agent <name>
#   tools/agentbench/agentbench.sh report
#   tools/agentbench/agentbench.sh selftest   (demo taskpack:good→PASS / bad→FAIL)
# 核心邏輯在 ab.py;這層只負責環境(stage 工具上 PATH)與 selftest 編排。
# 離線契約(鐵則 1):run/verify/report/selftest 一律不觸網。
set -e
cd "$(dirname "$0")/../.."
source builder/common.sh
export PATH="$STAGE_ROOT/bin:$PATH"
AB="$REPO_ROOT/tools/agentbench"

case "${1:-}" in
    verify) shift; exec "$STAGE_ROOT/bin/python3" "$AB/ab.py" verify "$@" ;;
    run)    shift; exec "$STAGE_ROOT/bin/python3" "$AB/ab.py" run "$@" ;;
    report) shift; exec "$STAGE_ROOT/bin/python3" "$AB/ab.py" report "$@" ;;
    selftest)
        W="$BUILDS_ROOT/agentbench-selftest"; rm -rf "$W"; mkdir -p "$W"
        TP="$AB/taskpack/demo/sum1to5"
        # (1) good 解 → verify 必須 PASS(rc 0)
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" verify "$TP" "$TP/selftest/good.v" \
            --agent selftest --results "$W" > "$W/good.log" 2>&1 || {
            cat "$W/good.log"; die "agentbench selftest:good 解應 PASS"; }
        # (2) bad 解 → verify 必須 FAIL(rc 非 0)
        if "$STAGE_ROOT/bin/python3" "$AB/ab.py" verify "$TP" "$TP/selftest/bad.v" \
            --agent selftest --results "$W" > "$W/bad.log" 2>&1; then
            cat "$W/bad.log"; die "agentbench selftest:bad 解應 FAIL"
        fi
        # (3) run 子命令:亂寫的 --cmd 不產 solution → validity FAIL 收案
        if "$STAGE_ROOT/bin/python3" "$AB/ab.py" run "$TP" --cmd 'true' \
            --agent selftest --results "$W" > "$W/run.log" 2>&1; then
            cat "$W/run.log"; die "agentbench selftest:無產物的 run 應 FAIL"
        fi
        # (4) report 彙總(含 3 筆結果,2 FAIL 1 PASS)
        "$STAGE_ROOT/bin/python3" "$AB/ab.py" report --results "$W" > "$W/report.md"
        grep -q "^3 run:1 PASS / 2 FAIL" "$W/report.md" || {
            cat "$W/report.md"; die "agentbench selftest:report 計數不符"; }
        ok="agentbench selftest:good→PASS、bad→FAIL、run 無產物→FAIL、report 計數正確"
        if [ -n "${SKIP_ZONE:-}" ]; then printf 'SKIP %s(%s)\n' "$ok" "$SKIP_ZONE"
        else printf '\033[32mPASS\033[0m %s\n' "$ok"; fi
        ;;
    *) die "用法: agentbench.sh verify|run|report|selftest ..." ;;
esac
