# CorrectBench taskpack(轉錄產物;勿手改 — tools/make_correctbench_taskpack.sh)

- 收錄 153 題(上游 156 題;靜態拒收 0、動態拒收 3,見 `REJECTS.md`)
- 授權 MIT(上游 commit a2dcd36097b9;`vendor/src/correctbench-fixture/PIN.txt`)
- 機判面:Eval1(golden DUT)+ Eval2(mutant 判決一致);judge =
  `tools/agentbench/correctbench_verify.py`;殼 = `tools/agentbench/verifiers/correctbench.sh`
  (以 stage 的 python3 / iverilog 執行 judge)
- 正控 = `selftest/good_tb.v`(golden TB + banner)必 PASS;負控 = `selftest/stub_tb.v`、
  `selftest/stub_broken_tb.v` 必 FAIL
- 每題 budget.seconds = (1+mutant 數)×30s(sim timeout)×1.5,下限 120;本批最大 495s
- 上游 mutant 總數 1499,轉錄保留 1495(剔除 = 編譯不過的 diff 片段,上游語義下等效 no-op)
