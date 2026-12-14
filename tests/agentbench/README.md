# tests/agentbench/ — SL1 chaos / 收屍 / 拒收 / SIGPIPE 守護 fixtures

自含、離線、決定性的 verify gate fixture(見 `docs/self-improve-plan-v1.md` §4 SL1 與 `tools/verify.sh` SL1 段):

- `hang-vvp/`:最小掛死 taskpack(`budget.seconds: 5`,TB 印出 `SL1_HANG_VVP_STARTED` 後 `forever #1`)— 驗證 `ab.py` 超時後 `_kill_process_group` 整組收屍(含孫代 `vvp`)、`result.json.class == "timeout"`、零殘留進程。
- `orfs-bad-config/`:三種 `orfs-sky130` 白名單越界形態(補既有 `selftest/bad` 單行未知變數名之外的缺口):
  - `val-inject/config.mk`:合法行前導 + 白名單內變數帶 `$(shell ...)` 值注入
  - `make-override/config.mk`:合法行前導 + 非 `export` 的 `override SDC_FILE := /dev/null`
  - `shell-meta/config.mk`:白名單內變數值段帶分號 shell metachar
- `sigpipe-log/`:多行輸出(>200 行,>16KB,帶 `SL1_LOG_BEGIN`/`SL1_LOG_END`/`PASS` 哨兵)最小 taskpack — 驗證 `ab.py run ... | head -1` 在管道早退斷開後,監管者仍正常收尾、無 `BrokenPipeError` 崩潰、detail log 與 `result.json` 全量落盤、零殘留進程。
