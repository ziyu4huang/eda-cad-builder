# Regression Baseline(Phase 2)

- 日期: 2026-12-10
- git: n/a
- 平台: linux-arm64
- 平行度: 8

## 版本
```
Yosys 0.44 (git sha1 UNKNOWN, g++ 13.3.0-6ubuntu2~24.04.1 -fPIC -O3)
Z3 version 5.5.0 - 64 bit
Yices 2.8.0
3.2.4
0.9.1
SBY
EQY (vendored yosys-0.44)
Python 3.12.16
```

## 結果: 47 PASS, 0 FAIL, 1 SKIP

```
PASS      1s e2e/ecp5
PASS      0s e2e/ice40
PASS      0s eqy/plugin-tests
SKIP      yosys/memories(需要 gawk;測試機未安裝)
PASS      1s icebox/tools
PASS      0s mcy/counter-sim
PASS      0s pyhdl/amaranth
PASS      0s pyhdl/migen
PASS      0s python/compileall
PASS      solver/bitwuzla(smt2 sat+unsat battery)
PASS      solver/boolector(smt2 sat+unsat battery)
PASS      solver/yices(smt2 sat+unsat battery)
PASS      solver/z3(smt2 sat+unsat battery)
PASS      0s sby/bmc-bitwuzla
PASS      0s sby/bmc-boolector
PASS      0s sby/bmc-btormc
PASS      0s sby/bmc-yices
PASS      0s sby/bmc-z3
PASS      0s sby/prove-yices
PASS     45s sby/upstream-tests
PASS      0s yosys/aiger
PASS      0s yosys/arch
PASS      8s yosys/asicworld
PASS      0s yosys/blif
PASS      9s yosys/bram
PASS     10s yosys/cxxrtl
PASS      2s yosys/fmt
PASS     79s yosys/fsm
PASS      6s yosys/hana
PASS      0s yosys/memfile
PASS     24s yosys/memlib
PASS      2s yosys/opt
PASS      2s yosys/opt_share
PASS      0s yosys/proc
PASS      2s yosys/realmath
PASS      0s yosys/rpc
PASS      2s yosys/sat
PASS      0s yosys/select
PASS      1s yosys/share
PASS      0s yosys/sim
PASS     19s yosys/simple
PASS     43s yosys/simple_abc9
PASS      0s yosys/svinterfaces
PASS      1s yosys/svtypes
PASS      4s yosys/techmap
PASS     10s yosys/various
PASS      9s yosys/verilog
PASS     18s yosys/xprop
```

## 說明

- `yosys/*`:yosys-0.44 上游回歸(suite 清單取自 Makefile `test:` 目標,建於 _builds 建置樹;
  序列執行 = 上游 make test 語意;排除 verific(專有庫)與 vloghtb(需網路);
  arch 需 bash>=4、memories 需 gawk — 測試機缺依賴時記 SKIP)
- `sby/*`:SymbiYosys BMC(prove/induction)與 per-solver 引擎;upstream-tests 為 sby 自帶測試(缺依賴自動跳過)
- `sby/bmc-btormc`:sby 的 btor 引擎(boolector btormc)
- `solver/*`:SMT2 known-answer battery(sat + unsat)
- `eqy/*`:EQY plugin 測試(yosys plugin 機制)
- `mcy/*`:MCY 突變覆蓋(模擬式 testbench,本 repo 最小範例)
- `e2e/*`:ICE40 與 ECP5 端到端(synth → PnR → bitstream)
- `icebox/*`:icebox_stat/explain/vlog + icepack↔iceunpack roundtrip(asc↔hlc 有 icestorm main 上游缺陷,見 MVP)
- `pyhdl/*`:amaranth / migen elaboration → yosys
- `python/*`:site-packages 全量語法掃描(compileall)+ import

詳細 log:_builds/regression-work/logs/<suite>.log
