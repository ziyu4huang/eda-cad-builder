# TODO 清單

> 按「一件事一個勾」拆;完成即刪列並在 commit 說明。路線圖總覽見 README,
> benchmark 面的差異清單見 [agent-benchmarks.md](agent-benchmarks.md) §3.3。

## 下個 session 起點(2026-12-13 squash 後)

**已收口**:yosys v0.71 升級(內建 sv-elab,Ibex 可綜合)+ C 段 Linux 收口,兩平台
斷網全綠(verify 72、regression darwin 62/linux 64、audit;詳 [sv-frontend.md](sv-frontend.md))。
**建議動線**:B1→B2→B3→B4(消費端接線是最短可見成效鏈;external repos 已備好、
core 端 `vendor/EXTERNAL.txt` + `tools/fetch-external.sh` 已有)→ A6(Ibex 進
OpenROAD,吃 B 段的 sky130hd)→ D1(RISC-V R0 組譯器,量小)→ E1(agent harness
骨架)。動工前掃 pitfalls(v0.71 相關條目已入「上游怪癖」與「magic 連環雷」段)。

## A. 補上現代 SystemVerilog 前端(Ibex 能模擬、不能綜合)

現況(2026-12-13 已消解):舊 pin yosys 0.44 的內建 SV 前端不吃套件限定型別
(`ibex_pkg::alu_op_e`,第一錯點 `ibex_alu.sv:10`)→ **升級 yosys v0.71**(sby/eqy/mcy
同 tag 鎖步),v0.67 起內建 sv-elab(`read_slang`;slang 核心 v12.1)。決定紀錄與
旗標對照 = [sv-frontend.md](sv-frontend.md)。

- [x] A1 決定紀錄落檔 `docs/sv-frontend.md`(read_slang × vendored Ibex 實驗:12,537
      generic cells、3 秒、零 patch)
- [x] A2 vendor 四件換 pin:yosys/sby/eqy/mcy → v0.71(上游 tag 慣例已改 `v0.x`)
- [x] A3 `builder/yosys.sh` 改寫 CMake(prefix 特例、`abc/.gitcommit` 改 hex gitlink、
      vendored .pc 接線、autotest.sh mkdir 鎖);eqy.sh 適配 v0.71 yosys-config;
      smtio bitwuzla patch 不再需要(v0.71 原生)
- [x] A4 組件接線不變(yosys 名稱/group 相同),兩平台離線建置驗證
- [x] A5 verify 72 項:新增 `read_slang` 綜合 Ibex gate;SERV / mac16 / counter /
      asap7 全鏈不退步(兩平台 regression 對照綠)
- [x] A7 兩平台驗證:Linux docker 斷網(verify 72/0/0 + regression 64/0/0 + audit)+
      darwin baseline;pitfalls 更新(`write_smt2` 需 async2sync、bitwuzla patch 消解、
      magic Linux 連環雷、sby v0.71 click/timeout、yosys 生成式測試 Makefile)
- [x] A8 文件同步:MVP / offline-rebuild / agent-benchmarks §3.3(標已消解)/
      regression driver 移植(MK_TEST_DIRS → make prep → `make all summary`)
- [ ] A6 Ibex 進 OpenROAD:sky130hd 或 asap7 P&R e2e(DRC 0)→ 第二個「RTL → GDS」真設計基線
- [ ] A8 文件同步:MVP.md 四列 tag、offline-rebuild.md、agent-benchmarks.md §3.3 標已消解、
      README 現況表

## B. Phase 7:ORFS + sky130 + KLayout 消費端

- [ ] B1 ORFS 26Q4 的 `flow/{scripts,Makefile,util,test}` + 小設計子集進 core(~1–30 MB)
- [ ] B2 sky130 消費端:`builder/pdk-sky130.sh`(驗 manifest → 解到 `share/pdk/sky130`);
      ORFS 的 sky130hd/hs/ram/io platform 目錄歸屬與取得方式
- [ ] B3 KLayout 消費端:`builder/klayout.sh`(呼叫 external repo 的 `install.sh`)+ GDS 讀回 gate
- [ ] B4 `environment` 設 `OPENROAD_EXE` / `YOSYS_EXE` / `KLAYOUT_EXE`;ORFS 內建設計在
      sky130hd 跑出 DRC 0 / LVS 0
- [ ] B5 `klayout` 命令列執行檔的取得方式(ORFS 內附 DRC deck 需要;wheel 不含)
- [ ] B6 external mirror 缺漏時的建置行為(全量模式是否強制、audit 如何記 SKIP)

## C. Linux 驗證收尾(2026-12-13)— ✅ 完成

- [x] C0 fresh-tree 雷(Cython/Tests package、numpy 15 個 tests/ 子套件;含一次「還原路徑
      少一層」的二過)— 詳 docs/pitfalls.md「slim 規則的潛伏雷」
- [x] C1 docker 斷網全量:verify 71/0/0 + regression 54/0/0 + audit PASS(run #11;
      共 11 跑 — 前四次倒在 pypkgs slim 雷,再四次倒在 magic 的 Linux 裸機雷:
      makedbh shebang、MCPP 退化成 cpp、LDFLAGS 被清空、tclmagic.so 的 `-lm -lz`,
      全進 pitfalls「magic 連環雷」段)
- [x] C2 `docs/regression-baseline-linux-arm64.md` 重產(git 欄記 a4bbff062 容器樹來源)
- [x] C3 README 的「Linux 驗證進行中」註記改為現況表述

## D. Phase 9:RISC-V 軟體工具(由小到大)

- [ ] D1 R0:repo 內 RV32I/E 組譯器(python)→ SERV / Ibex 跑組合語言程式
- [ ] D2 R1:binutils(`as` / `ld` / `objcopy`;來源 ~25 MB,評估進 core)
- [ ] D3 R2(external、optional):GCC cross + picolibc

## E. Agent 評測 harness

- [ ] E1 `tools/agentbench/` 骨架:`run / verify / report`、`task.yaml`、預算計量、結果目錄
- [ ] E2 轉錄 VerilogEval / CVDP 公開題(不自創題)
- [ ] E3 版本漂移鑑別:暫時並存 variants,差異逐筆歸類(工具能力 / 題目側 / 我們的包裝)
- [ ] E4 cocotb 1.9.2 vs 2.0.1 的差異鑑別與消解
