#!/usr/bin/env bash
# correctbench verifier — Eval1(交付 TB 對 golden DUT 必過)+ Eval2(逐 mutant 與 golden TB
# 判決一致;上游 TB4_eval 語義)。實作 = tools/agentbench/correctbench_verify.py。
# 參數由 ab.py 以 env 傳入:AB_TB(private/golden_tb.v;其目錄 = golden_dut.v 與 mutants/ 的根)/
#   AB_DUTS(solution/*.v = agent 交付的 testbench)/ AB_LOG / AB_METRIC(可選)。
# 用 stage 的 python3 + iverilog(不吃 PATH 上的系統 python);退出碼 0 = PASS、1 = FAIL、
#   2 = HARNESS(判定行由 python 端寫 stdout)。
set -e
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
STAGE_BIN="$REPO/output/stage/bin"
export PATH="$STAGE_BIN:$PATH"
: "${AB_TB:?}" "${AB_DUTS:?}"
exec "$STAGE_BIN/python3" "$REPO/tools/agentbench/correctbench_verify.py"
