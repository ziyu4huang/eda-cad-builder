#!/usr/bin/env bash
# cvdp-agentic verifier — CVDP agentic / agentic-heavy 官方 harness 的離線執行。
# 本檔 = 安裝到 tools/agentbench/verifiers/cvdp-agentic.sh 的建議內容(逐字複製即可;
# 該目錄不在本輪可改路徑內,由主 session 落檔)。實作 = tools/agentbench/cvdp_agentic_verifier.py。
# 參數由 ab.py 以 env 傳入(_run_verifiers):
#   AB_TB      = taskpack/private/run/svc-<n>.json(service 規格;其目錄的上兩層 = taskpack 目錄)
#   AB_LOG     = log 檔;AB_METRIC = metric JSON 路徑(可選);cwd = rundir(solution/ 在此)
#   AB_TOP / AB_DUTS / AB_EXPECT = ab.py 必填欄位,本 verifier 不吃(檔案發現自走 solution/ 全樹)
# 退出碼:0 = PASS、1 = FAIL(交付或起始狀態不過)、2 = HARNESS(量測管線異常,不記分);
# 判定行寫 stdout,前綴 PASS / FAIL: / HARNESS。
# 工具鏈:stage 的 python3 / iverilog / vvp / verilator + cocotb 2.0.1 variant(_variants/cocotb2;
# 官方 runner 用 cocotb_tools.runner = cocotb 2.x API;stage 的 1.9.2 跑不了)。worktree 沒有
# _variants symlink 時可設 COCOTB2_VARIANT=<路徑> 指過去。
set -e
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
exec "$REPO/output/stage/bin/python3" "$REPO/tools/agentbench/cvdp_agentic_verifier.py"
