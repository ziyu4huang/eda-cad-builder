# agentbench — agent 評測 harness(E1/AB1 骨架)

設計全文:[docs/agent-benchmarks.md](../../docs/agent-benchmarks.md) §4(隔離 /
預算 / 有效性先於分數 / 重現性)。本骨架 = AB1 的 harness 層;**題目轉錄
(VerilogEval/CVDP 公開集)= AB1b,走鐵則 3 產生器 → committed taskpack,不在骨架內**。

## 契約

```
tools/agentbench/
  agentbench.sh            # 入口:verify / run / report / selftest(環境層)
  ab.py                    # 核心:task.yaml、validity 閘、verifier 編排、result.json
  taskpack/<bench>/<task>/ # task.yaml + public/(agent 可見)+ private/(verifier 專用)
  profiles.d/*.yaml        # 工具鏈 profile(現只有 core;variants 進來加檔不動舊檔)
  verifiers/*.sh           # 每種指標一個可獨立執行的 verifier(sim-iverilog、cocotb2)
  results/                 # 每次 run 一個目錄(gitignored;摘要進 docs/ 由 report 產)
```

`task.yaml` 欄位:`task/bench/profile/budget.seconds/verifiers[](tb、top、dut
glob、expect;cocotb2 另吃 params/param_sweep/plusargs/srcs、ngspice-sky130
另吃 ports、orfs-sky130 另吃 srcs)/validity[](glob)/hidden[]`。
見 `taskpack/demo/sum1to5/task.yaml`。題目集:

- `taskpack/cvdp/` = **CVDP 全量 208 題**(2026-12-13 轉錄 209 題;2026-12-14 SL2 轉錄自檢後 209→208:新拒 7 + 解鎖 6,`tools/make_cvdp_taskpack.sh`
  決定性轉錄;302 題可機判面經契約過濾,93 題拒收全歸類;cocotb2 verifier =
  cocotb 2.0.1 variant × icarus runner,results.xml 機判;**AB2 驗收 = stub-copy
  SL2 後兩次 run 208/208 零差 + 分數檔 docs/agentbench-cvdp-baseline.md**)
- `taskpack/sky130/` = AB3 自建題(CLOSER 格式;ORFS sky130hd/gcd 後端收斂,
  orfs-sky130 verifier = 全流程 + Magic DRC + WNS 三閘)
- `taskpack/adb/` = AB4 轉錄題(Analog Design Bench;ngspice-sky130 verifier =
  結構閘 + 官方 verify.py 轉錄的 15 PVT×VCM 電氣矩陣)

## 隔離規則(已實作)

- agent(`run --cmd`)的沙箱 = `rundir/work/`,只有 `public/` 副本 + 它自己的產物;
  `private/`(TB)永不進 work。
- verifier 讀 TB 用**唯讀絕對路徑**(`AB_TB`),不吃 cwd 副本;agent 自報一律不算,
  PASS/FAIL 由 verifier 重算。
- validity 閘(dut glob 有檔)不過 → overall FAIL,**verifier 一個都不跑**。

## 預算(骨架現況)

`budget.seconds` 由 ab.py 強制(subprocess timeout)+ 逐 verifier 記錄秒數進
result.json;工具呼叫計數 shim(sim/synth/pnr 次數)= AB1b。

## selftest(verify gate)

`agentbench.sh selftest` = good 解 → PASS、bad 解 → FAIL、run 無產物 → validity
FAIL、report 計數正確 — 四斷言,吃 `taskpack/demo/sum1to5/selftest/{good,bad}.v`。
結果丟 `_builds/agentbench-selftest/`(不汙染 results/)。
