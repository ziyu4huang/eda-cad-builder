# NOTICE — nl2sva_human / fsm_transition_1

- 來源:NVlabs/FVEval,commit 141afe7dcf03a0b86547b94657d9d610b6087724
  (快取 `vendor/src/fveval-fixture/`,PIN.txt 有 URL/抓取日/排除清單)。
- 授權:Apache-2.0(上游 repo 根 LICENSE,NVIDIA Copyright 2024);本題內容
  (prompt / testbench / 參考斷言)逐字轉錄自上游資料集,授權隨附。
- 評分與上游差異:上游 = Jasper PEC(加密 app `tool_scripts/pec/pec.tcle`,
  商用工具);本 pack = yosys/sby 無界等價證明,支援片段與 fail-closed 政策
  見 `tools/agentbench/fveval_desugar.py` 檔頭註解。片段外 agent 交付判 FAIL
  (與官方「不等價」同向);ref 在片段外的題目已拒收不產出。
- 預算 600 秒 = 正控最大 wall 的 x5 餘裕(標定證據見收錄 report)。
