# 覆蓋矩陣 — 工具鏈段 × 保證(閘 / suite / 題 / skill)

> 由 `tools/coverage-gen.sh` 自動重生(audit 以 `--check` 把關過期;**不要手改**)。
> 單一真相:`builder/components.tsv`(段)、`tools/verify-gates.tsv`(閘)、`tools/plan-tests.sh`(suite ↔ 組件)、
> `tools/agentbench/taskpack/`(題)、`.agents/skills/`(skill)。「—」= 該段沒有那一類保證 = 登記的缺口(文末)。

## 1. 段 × 閘(verify.sh 計數 = `tools/verify-gates.sh count` = 139;登錄表 `tools/verify-gates.tsv` 140 列,含 2 列平台條件變體)

| 工具鏈段 | 組件數(components.tsv) | verify 閘數 | 閘 id | 掛 guard 的組件 | 負控閘 self / 未證鑑別力(absent;債) | regression suite 數 | suite globs |
|---|---|---|---|---|---|---|---|
| core(版本) | 31 | 7 | 1–7 | openfpgaloader,yosys,nextpnr-ice40,verilator,icestorm,iverilog | 0 / 0 | 1 | python/compileall |
| RTL 前端 | 0 | 3 | 21–23 | python,slang | 0 / 1 | — | — |
| 模擬 / Python HDL | 5 | 7 | 40–48 | yosys,pypkgs,iverilog,verilator | 0 / 0 | 3 | pyhdl/amaranth, xls/hls, pyhdl/migen |
| formal | 10 | 15 | 10–36 | boolector,bitwuzla,yosys,sby,yices,z3,eqy,mcy | 0 / 0 | 19 | e2e/serv-ecp5, xls/gds, eqy/plugin-tests, xls/synth-pnr, sby/prove-yices, mcy/counter-sim, sby/upstream-tests, sby/bmc-bitwuzla, e2e/ice40, sby/bmc-yices, sby/bmc-btormc, sby/bmc-boolector, e2e/orfs-ibex, e2e/ecp5, sby/bmc-z3, e2e/i2c-xls-gds, e2e/orfs-ibex-drc, e2e/serv-pnr, e2e/i2c-sv-gds |
| 綜合 / STA / P&R | 8 | 8 | 8–49 | yosys,openroad,opensta | 0 / 2 | 19 | xls/synth-pnr, sby/bmc-z3, e2e/i2c-xls-gds, sby/bmc-yices, sby/bmc-boolector, eqy/plugin-tests, e2e/orfs-ibex, sby/bmc-btormc, xls/gds, sby/prove-yices, e2e/ecp5, e2e/ice40, sby/bmc-bitwuzla, mcy/counter-sim, sby/upstream-tests, e2e/orfs-ibex-drc, e2e/serv-ecp5, e2e/serv-pnr, e2e/i2c-sv-gds |
| signoff(DRC/LVS) | 5 | 8 | 115–122 | magic,netgen | 2 / 2 | 4 | e2e/i2c-xls-gds, e2e/orfs-ibex, e2e/i2c-sv-gds, e2e/orfs-ibex-drc |
| RTL→GDS flow(ORFS) | 0 | 5 | 126–130 | expat,orfs,magic,pdk-sky130,yosys,klayout,netgen,openroad | 0 / 2 | — | — |
| RTL→GDS flow(Ibex) | 0 | 3 | 123–125 | yosys,verilator | 0 / 0 | — | — |
| 真設計基線(SERV) | 0 | 10 | 50–59 | yosys,yices,opensta,iverilog,openroad,pypkgs,prjtrellis,nextpnr-ecp5,sby | 0 / 1 | — | — |
| FPGA | 7 | 7 | 24–39 | nextpnr-ecp5,icestorm,nextpnr-ice40,prjtrellis,yosys | 0 / 0 | 20 | mcy/counter-sim, eqy/plugin-tests, xls/synth-pnr, sby/upstream-tests, sby/bmc-z3, e2e/ecp5, e2e/ice40, e2e/i2c-sv-gds, sby/bmc-bitwuzla, e2e/i2c-xls-gds, sby/bmc-yices, e2e/orfs-ibex, icebox/tools, sby/bmc-boolector, xls/gds, sby/prove-yices, e2e/serv-pnr, sby/bmc-btormc, e2e/orfs-ibex-drc, e2e/serv-ecp5 |
| HLS | 5 | 5 | 110–114 | iverilog,openroad,xls | 0 / 0 | 22 | sby/bmc-btormc, pyhdl/amaranth, mcy/counter-sim, xls/hls, eqy/plugin-tests, e2e/ice40, sby/bmc-yices, pyhdl/migen, e2e/orfs-ibex, sby/bmc-boolector, sby/bmc-bitwuzla, e2e/i2c-xls-gds, e2e/i2c-sv-gds, e2e/ecp5, e2e/serv-pnr, e2e/serv-ecp5, e2e/orfs-ibex-drc, sby/prove-yices, xls/synth-pnr, xls/gds, sby/upstream-tests, sby/bmc-z3 |
| 類比 | 0 | 2 | 45–46 | ngspice | 0 / 0 | — | — |
| 軟體 | 0 | 4 | 60–63 | sby,iverilog,yices | 1 / 0 | — | — |
| 評測 harness | 1 | 43 | 64–105 | cocotb2-variant,pdk-sky130,orfs,magic,verilator,iverilog,yosys,klayout,openroad,ngspice | 24 / 0 | — | — |
| 評測 harness(chaos) | 0 | 4 | 106–109 | cocotb2-variant,iverilog,orfs | 4 / 0 | — | — |
| 其他(e2e) | 0 | 9 | 131–139 | pypkgs,sby,yices,verilator,xls,iverilog | 3 / 0 | — | — |

## 2. Benchmark 面(題 ↔ verifier ↔ 正控)

| pack | 題數 | 正控面(selftest/good) | verifiers(×題數) |
|---|---|---|---|
| adb | 50 | 有(selftest/good) | ngspice-sky130×50  |
| correctbench | 153 | 有(selftest/good) | correctbench×153  |
| cvdp | 268 | 無(上游不釋出參考解;proven 記 NOTRUN) | cocotb2×265 cid007-lint×24 cid007-synth×16  |
| cvdp_agentic | 162 | 無(上游不釋出參考解;proven 記 NOTRUN) | cvdp-agentic×172  |
| demo | 4 | 有(selftest/good) | sim-iverilog×1 cocotb2×1 cid007-synth×1 cid007-lint×1  |
| floorset | 11 | 有(selftest/good) | floorset-cost×11  |
| fveval | 262 | 有(selftest/good) | fveval-pec×262  |
| hls-eval | 15 | 有(selftest/good) | hlscpp-run×15  |
| netlistbench | 2342 | 有(selftest/good) | netlistbench-oracle×2342  |
| rtlbenchls | 603 | 有(selftest/good) | rtlbenchls×603  |
| rtllm | 48 | 有(selftest/good) | sim-iverilog×48  |
| sky130 | 2 | 有(selftest/good) | orfs-tune×1 orfs-sky130×1  |
| verilogeval | 310 | 有(selftest/good) | sim-iverilog×310  |
| veriscope | 501 | 無(上游不釋出參考解;proven 記 NOTRUN) | sim-iverilog×501  |

## 3. Skills(`.agents/skills/`;契约 = `tools/skill-lint.sh` S1–S4)

eda-baseline eda-bench-collect eda-dispatch eda-lesson-intake eda-linux-docker eda-long-run-protocol eda-rtl2gds eda-sim-tb eda-skill-authoring 

## 4. 缺口(登記為債;見 `docs/lessons.tsv` landing=debt)

- cvdp / cvdp_agentic / veriscope:上游不釋出參考解 → proven 正控面 NOTRUN(負控面 = verify.sh 既有 stub 閘)。
- verify 閘負控盤點(登錄表第 8 欄 negctl,`tools/verify-gates.sh negctl`):self 34 / absent 8 / — 97。absent = 判準為否定斷言(零 violation / 零診斷 / match uniquely)但未用壞例證明鑑別力 → 債清單:#22 #30 #31 #56 #117 #120 #129 #130 (其中 #117/#120 同段另有配對負向閘;真債 = #22 #30 #31 #56 #129 #130)。
- 「類比」「signoff」段的 regression suite 若為 — :該段目前只由 verify 閘與 taskpack 覆蓋。
