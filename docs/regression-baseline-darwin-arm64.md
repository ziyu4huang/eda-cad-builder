# Regression Baseline

- 日期: 2026-12-12
- git: 4a2bab072
- 平台: darwin-arm64
- 硬體: Apple M5 Max × 18 cores
- 平行度: 8
- 總耗時: 458s(速度基線;times 隨硬體/負載浮動,FAIL/PASS 才是判準)

## 版本
```
Yosys 0.44 (git sha1 UNKNOWN, clang++ 21.0.0 -fPIC -O3)
Z3 version 5.5.0 - 64 bit
Yices 2.8.0
3.2.4
0.9.1
SBY
EQY (vendored yosys-0.44)
Python 3.12.16
```

## 結果: 46 PASS, 0 FAIL, 2 SKIP

```
SKIP      yosys/arch(需 bash >= 4 的 associative array;macOS 系統 bash 為 3.2)
PASS      0s e2e/ecp5
PASS      1s e2e/ice40
PASS      0s eqy/plugin-tests
SKIP      yosys/memories(需要 gawk;測試機未安裝)
PASS      1s icebox/tools
PASS      0s mcy/counter-sim
PASS      0s pyhdl/amaranth
PASS      0s pyhdl/migen
PASS      1s python/compileall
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
PASS     55s sby/upstream-tests
PASS      1s yosys/aiger
PASS     17s yosys/asicworld
PASS      0s yosys/blif
PASS     11s yosys/bram
PASS     13s yosys/cxxrtl
PASS      3s yosys/fmt
PASS     80s yosys/fsm
PASS     11s yosys/hana
PASS      0s yosys/memfile
PASS     71s yosys/memlib
PASS      4s yosys/opt
PASS     11s yosys/opt_share
PASS      0s yosys/proc
PASS     25s yosys/realmath
PASS      0s yosys/rpc
PASS      3s yosys/sat
PASS      0s yosys/select
PASS      2s yosys/share
PASS      0s yosys/sim
PASS     33s yosys/simple
PASS     43s yosys/simple_abc9
PASS      1s yosys/svinterfaces
PASS      0s yosys/svtypes
PASS      5s yosys/techmap
PASS     13s yosys/various
PASS     14s yosys/verilog
PASS     38s yosys/xprop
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
