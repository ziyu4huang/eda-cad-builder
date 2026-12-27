# Regression Baseline

- 日期: 2026-12-24
- git: 3f1055d31
- 平台: darwin-arm64
- 硬體: Apple M5 Max × 18 cores
- 平行度: 8
- 總耗時: 2592s(速度基線;times 隨硬體/負載浮動,FAIL/PASS 才是判準)

## 版本
```
Yosys 0.71+ (git sha1 b4f96e963, Release, AppleClang /usr/bin/c++ 21.0.0.21000401) [git@github.com:ziyu4huang/eda-cad-builder at main]
Z3 version 5.5.0 - 64 bit
Yices 2.8.0
3.2.4
0.9.1
SBY
EQY (vendored yosys v0.71)
Python 3.12.16
```

## 結果: 66 PASS, 0 FAIL, 2 SKIP

```
SKIP      yosys/arch(需 bash >= 4 的 associative array;macOS 系統 bash 為 3.2)
PASS      0s e2e/ecp5
PASS    179s e2e/i2c-sv-gds
PASS    159s e2e/i2c-xls-gds
PASS      1s e2e/ice40
PASS   1659s e2e/orfs-ibex
PASS      1s e2e/orfs-ibex-drc
PASS      1s e2e/serv-ecp5
PASS     17s e2e/serv-pnr
PASS      1s eqy/plugin-tests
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
PASS      0s sby/serv_alu-yices
PASS     96s sby/upstream-tests
PASS      0s xls/gds
PASS      1s xls/hls
PASS      4s xls/synth-pnr
PASS      1s yosys/aiger
PASS      2s yosys/alumacc
PASS     33s yosys/arith_tree
PASS     17s yosys/asicworld
PASS      0s yosys/blif
PASS      5s yosys/bram
PASS      3s yosys/bugpoint
PASS      0s yosys/check_mem
PASS     12s yosys/cxxrtl
PASS      3s yosys/fmt
PASS     57s yosys/fsm
PASS      6s yosys/hana
PASS      1s yosys/liberty
PASS      0s yosys/memfile
PASS     69s yosys/memlib
PASS      4s yosys/opt
PASS     34s yosys/opt_share
PASS      1s yosys/peepopt
PASS      0s yosys/proc
PASS      5s yosys/realmath
PASS      0s yosys/rpc
PASS      1s yosys/rtlil
PASS      2s yosys/sat
PASS      1s yosys/sdc
PASS      0s yosys/select
PASS      2s yosys/share
PASS      1s yosys/sim
PASS     35s yosys/simple
PASS     39s yosys/simple_abc9
PASS      0s yosys/svinterfaces
PASS      1s yosys/svtypes
PASS     49s yosys/symfpu
PASS      9s yosys/techmap
PASS     16s yosys/various
PASS     18s yosys/verilog
PASS      0s yosys/write_verilog
PASS     42s yosys/xprop
```

## 說明

- `yosys/*`:yosys v0.71 上游回歸(suite 清單取自 tests/Makefile 的 MK_TEST_DIRS;
  v0.71 起為生成式 Makefile — 先 make prep 逐目錄 generate_mk.py,再逐 suite make test;
  YOSYS/ABC/SBY 以 env 指向 stage;序列執行 = 上游 make test 語意;排除 verific(專有庫)、
  vloghtb(需網路)、arch/* vendor 子目錄、abc_new(需外部工具)、上游自標 not-run 的 dirs;
  arch 需 bash>=4、memories 需 gawk — 測試機缺依賴時記 SKIP)
- `sby/*`:SymbiYosys BMC(prove/induction)與 per-solver 引擎;upstream-tests 為 sby 自帶測試(缺依賴自動跳過;v0.71 起 slim 掉硬性依賴 GNU timeout 的 regression/jobserver_timeout — 見 vendor.sh)
- `sby/serv_alu-yices`:SERV 真設計基線 — serv_alu bool 路徑組合性質(xor/or/and/zero)
- `sby/bmc-btormc`:sby 的 btor 引擎(boolector btormc)
- `solver/*`:SMT2 known-answer battery(sat + unsat)
- `eqy/*`:EQY plugin 測試(yosys plugin 機制)
- `mcy/*`:MCY 突變覆蓋(模擬式 testbench,本 repo 最小範例)
- `e2e/*`:ICE40 與 ECP5 端到端(synth → PnR → bitstream);serv-* 為 SERV RV32E 真設計(ECP5 位元流 + asap7 P&R DRT 零 violation);
  orfs-ibex 為 Ibex RV32IMC 真設計 × ORFS sky130hd(read_slang 綜合 → P&R → GDS;
  -drc = Magic sky130A DRC 零違規)— 第二個 RTL→GDS 真設計基線,詳 tests/orfs/README.md;
  i2c-sv-gds / i2c-xls-gds = I2C master IP 兩個前端(手寫 RTL / XLS-DSLX kernel)× ORFS sky130hd
  → GDS → Magic DRC 零違規 → netgen LVS match → WNS ≥ 0(tests/i2c/run_gds.sh;契約 tests/i2c/README.md)
- `xls/*`:XLS HLS 前端(Phase 5)spec → GDS 全鏈:DSLX → IR → opt → combinational
  Verilog → iverilog self-checking TB → asap7 綜合 → OpenROAD P&R(零 DRC)→ GDSII;
  序列相依,動線同 tools/xls2gds.sh
- `icebox/*`:icebox_stat/explain/vlog + icepack↔iceunpack roundtrip(asc↔hlc 有 icestorm main 上游缺陷,見 MVP)
- `pyhdl/*`:amaranth / migen elaboration → yosys
- `python/*`:site-packages 全量語法掃描(compileall)+ import

詳細 log:_builds/regression-work/logs/<suite>.log
