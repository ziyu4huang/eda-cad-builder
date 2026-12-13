# TODO 清單

> 按「一件事一個勾」拆;完成即刪列並在 commit 說明。路線圖總覽見 README,
> benchmark 面的差異清單見 [agent-benchmarks.md](agent-benchmarks.md) §3.3。

## A. 補上現代 SystemVerilog 前端(Ibex 能模擬、不能綜合)

現況:yosys 0.44 與 iverilog v13_0 的內建 SV 前端不支援 port / parameter 宣告裡的
套件限定型別(`ibex_pkg::alu_op_e`;第一個錯誤點 `ibex_alu.sv:10`),只有 Verilator
吃得下 Ibex → Ibex 沒有綜合路徑,也就進不了 yosys → OpenROAD。

- [ ] A1 盤點兩個候選並擇一(`docs/` 落一段決定紀錄)
  - [ ] `yosys-slang` 外掛(slang 為 C++ 原始碼):量來源與安裝體積、確認 yosys 0.44
        相容的 release、是否需要 yosys 以共享函式庫形式建置、兩平台自建可行性
  - [ ] sv2v:Haskell;官方預建檔無 Linux arm64、原始碼建置需 GHC → 與離線自建契約衝突
        (只作對照,除非有新的取得方式)
- [ ] A2 vendor 選定者(`tools/vendor.sh` + `vendor/MANIFEST.txt` pin)
- [ ] A3 `builder/<name>.sh`(離線、兩平台;沿用 common.sh 慣例)
- [ ] A4 `builder/components.tsv` 接線(group、unit、sources、deps)+ `tools/build.sh --check`
- [ ] A5 verify gate:yosys 經新前端讀進 Ibex 並 `synth -top ibex_core`(stat 有 cell 數)
- [ ] A6 既有設計不退步:SERV / XLS mac16 / counter 走新舊兩種讀法結果一致(等價或 cell 數相符)
- [ ] A7 Ibex 進 OpenROAD:asap7 或 sky130hd P&R e2e(DRC 0)→ 第二個「RTL → GDS」真設計基線
- [ ] A8 兩平台驗證(verify / regression / audit + Linux docker 斷網)+ baseline doc + pitfalls
- [ ] A9 回頭更新差異清單(agent-benchmarks.md §3.3 該列標為已消解)與 README 現況表

## B. Phase 7:ORFS + sky130 + KLayout 消費端

- [ ] B1 ORFS 26Q4 的 `flow/{scripts,Makefile,util,test}` + 小設計子集進 core(~1–30 MB)
- [ ] B2 sky130 消費端:`builder/pdk-sky130.sh`(驗 manifest → 解到 `share/pdk/sky130`);
      ORFS 的 sky130hd/hs/ram/io platform 目錄歸屬與取得方式
- [ ] B3 KLayout 消費端:`builder/klayout.sh`(呼叫 external repo 的 `install.sh`)+ GDS 讀回 gate
- [ ] B4 `environment` 設 `OPENROAD_EXE` / `YOSYS_EXE` / `KLAYOUT_EXE`;ORFS 內建設計在
      sky130hd 跑出 DRC 0 / LVS 0
- [ ] B5 `klayout` 命令列執行檔的取得方式(ORFS 內附 DRC deck 需要;wheel 不含)
- [ ] B6 external mirror 缺漏時的建置行為(全量模式是否強制、audit 如何記 SKIP)

## C. Linux 驗證收尾(2026-12-13 起)

- [ ] C0 已修的兩顆 fresh-tree 雷(Cython/Tests package、numpy 15 個 tests/ 子套件;含一次「還原路徑少一層」的二過)— 詳 docs/pitfalls.md「slim 規則的潛伏雷」
- [ ] C1 docker 斷網全量:verify 71 項(含 Magic / netgen / Ibex 新增 10 項)、regression、audit
      (第 5 次續跑中:/tmp/eda-linux-test,/tmp/linux-p68e.log,START=pypkgs;前四次分別倒在
       Cython/Tests、numpy tests ×2、還原路徑少一層)
- [ ] C2 `docs/regression-baseline-linux-arm64.md` 重產並 commit
- [ ] C3 README 的「Linux 驗證進行中」註記移除

## D. Phase 9:RISC-V 軟體工具(由小到大)

- [ ] D1 R0:repo 內 RV32I/E 組譯器(python)→ SERV / Ibex 跑組合語言程式
- [ ] D2 R1:binutils(`as` / `ld` / `objcopy`;來源 ~25 MB,評估進 core)
- [ ] D3 R2(external、optional):GCC cross + picolibc

## E. Agent 評測 harness

- [ ] E1 `tools/agentbench/` 骨架:`run / verify / report`、`task.yaml`、預算計量、結果目錄
- [ ] E2 轉錄 VerilogEval / CVDP 公開題(不自創題)
- [ ] E3 版本漂移鑑別:暫時並存 variants,差異逐筆歸類(工具能力 / 題目側 / 我們的包裝)
- [ ] E4 cocotb 1.9.2 vs 2.0.1 的差異鑑別與消解
