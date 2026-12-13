# Regression Baseline

- 日期: 2026-12-13
- git: ab3ad730a(容器樹 = 升級後工具鏈 yosys v0.71 + sim slim;rsync 同步)
- 平台: linux-arm64
- 硬體: Apple M5 Max (docker host) × 18 cores
- 平行度: 8
- 總耗時: 509s(速度基線;times 隨硬體/負載浮動,FAIL/PASS 才是判準)

## 版本
```
Yosys 0.71+post (git sha1 UNKNOWN, Release, GNU /usr/bin/c++ 13.3.0)
Z3 version 5.5.0 - 64 bit
Yices 2.8.0
3.2.4
0.9.1
SBY
EQY (vendored yosys v0.71)
Python 3.12.16
```

## 結果: 64 PASS, 0 FAIL, 0 SKIP

```
PASS      0s e2e/ecp5
PASS      1s e2e/ice40
PASS      2s e2e/serv-ecp5
PASS     22s e2e/serv-pnr
PASS      1s eqy/plugin-tests
PASS      1s icebox/tools
PASS      1s mcy/counter-sim
PASS      0s pyhdl/amaranth
PASS      0s pyhdl/migen
PASS      0s python/compileall
PASS      solver/bitwuzla(smt2 sat+unsat battery)
PASS      solver/boolector(smt2 sat+unsat battery)
PASS      solver/yices(smt2 sat+unsat battery)
PASS      solver/z3(smt2 sat+unsat battery)
PASS      1s sby/bmc-bitwuzla
PASS      1s sby/bmc-boolector
PASS      0s sby/bmc-btormc
PASS      1s sby/bmc-yices
PASS      1s sby/bmc-z3
PASS      1s sby/prove-yices
PASS      1s sby/serv_alu-yices
PASS     97s sby/upstream-tests
PASS      0s xls/gds
PASS      0s xls/hls
PASS      4s xls/synth-pnr
PASS      1s yosys/aiger
PASS      1s yosys/alumacc
PASS      1s yosys/arch
PASS     36s yosys/arith_tree
PASS      8s yosys/asicworld
PASS      0s yosys/blif
PASS      4s yosys/bram
PASS      0s yosys/bugpoint
PASS      0s yosys/check_mem
PASS     12s yosys/cxxrtl
PASS      2s yosys/fmt
PASS     66s yosys/fsm
PASS      4s yosys/hana
PASS      0s yosys/liberty
PASS      0s yosys/memfile
PASS     32s yosys/memlib
PASS      5s yosys/memories
PASS      4s yosys/opt
PASS     17s yosys/opt_share
PASS      1s yosys/peepopt
PASS      0s yosys/proc
PASS      2s yosys/realmath
PASS      0s yosys/rpc
PASS      0s yosys/rtlil
PASS      3s yosys/sat
PASS      0s yosys/sdc
PASS      0s yosys/select
PASS      1s yosys/share
PASS      0s yosys/sim
PASS     18s yosys/simple
PASS     52s yosys/simple_abc9
PASS      0s yosys/svinterfaces
PASS      0s yosys/svtypes
PASS     53s yosys/symfpu
PASS      7s yosys/techmap
PASS     14s yosys/various
PASS     10s yosys/verilog
PASS      0s yosys/write_verilog
PASS     25s yosys/xprop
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
- `e2e/*`:ICE40 與 ECP5 端到端(synth → PnR → bitstream);serv-* 為 SERV RV32E 真設計(ECP5 位元流 + asap7 P&R DRT 零 violation)
- `xls/*`:XLS HLS 前端(Phase 5)spec → GDS 全鏈:DSLX → IR → opt → combinational
  Verilog → iverilog self-checking TB → asap7 綜合 → OpenROAD P&R(零 DRC)→ GDSII;
  序列相依,動線同 tools/xls2gds.sh
- `icebox/*`:icebox_stat/explain/vlog + icepack↔iceunpack roundtrip(asc↔hlc 有 icestorm main 上游缺陷,見 MVP)
- `pyhdl/*`:amaranth / migen elaboration → yosys
- `python/*`:site-packages 全量語法掃描(compileall)+ import

詳細 log:_builds/regression-work/logs/<suite>.log
