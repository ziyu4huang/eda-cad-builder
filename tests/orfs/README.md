# tests/orfs/ — ORFS sky130hd signoff fixtures

verify.sh 的 Phase 7 gate 群用(ORFS e2e → GDS → Magic DRC → netgen LVS)。
被測對象不是固定 fixture 檔,而是**當次 verify 的 ORFS e2e 產物**(sky130hd/gcd,
`WORK_HOME=$WORK/orfs` 下的 `results/sky130hd/gcd/base/`)— gate 驗的是
「套件工具鏈能不能跑完整條 ORFS flow 並過 signoff」,所以 fixture 只有腳本:

| 檔案 | 用途 |
|---|---|
| `signoff_drc.tcl` | Magic 對 merged GDS 跑 sky130A DRC(判 `drc listall why` 長度 = 0)|
| `signoff_extract.tcl` | Magic `extract all` + `ext2spice lvs`(LVS 版圖端來源)|
| `lvs_prep.py` | LVS 前置:兩側 cell 砍成空 subckt(blackbox)、剝頂層 VDD/VSS、濾 tap 實例 |
| `signoff_lvs.tcl` | netgen `model blackbox on` + `lvs`(gate 級比對)|
| `gds_readback.py` | klayout.db 讀回 GDS(top cell / cells / layers 斷言)|

## ibex 設定(A6;regression `e2e/orfs-ibex` / `e2e/orfs-ibex-drc` 用)

第二個「RTL → GDS」真設計基線:Ibex(RV32IMC)× ORFS sky130hd platform,
以套件 yosys 的內建 sv-elab 綜合(ORFS `SYNTH_HDL_FRONTEND=slang`;上游 26Q4
同款路徑,但 RTL 換成自家的 vendored Ibex v2.1.0,非上游的 ibex_sv 快照)。
回歸 suite 在 `tools/regression.sh`(e2e 全鏈 → GDS;`-drc` = Magic sky130A DRC
零違規),baseline doc 逐平台追蹤。

本目錄的 `ibex/` 三檔是 committed 真相,由 `builder/orfs.sh` 建置期 materialize
進 stage(`designs/sky130hd/ibex/` + `designs/src/ibex/`):

| 檔案 | 用途 |
|---|---|
| `ibex/config.mk` | 設計設定(VERILOG_FILES 由 files.f 驅動、slang 前端、utilization/density/CTS 群)|
| `ibex/constraint.sdc` | 時序約束(clk_i 8ns;內容 = upstream 26Q4 同名設計)|
| `ibex/fastroute.tcl` | 全域繞線 layer adjustment(上游同)|

RTL 來源 = `tests/ibex/ibex_core.f` 清單(vendor/src/ibex v2.1.0)— builder 剝前綴
複製到 `designs/src/ibex/` 並生成 `files.f`,include 目錄整棵複製(清單外的 `.svh`
只被 `-I` 引用)。不進 vendor/src/orfs whitelist:vendor refresh 會以上游 tarball
重生 whitelist 樹,authored 檔會被蓋掉 — 「fixture + 建置期 materialize」避開。

## LVS 為何是 gate 級(blackbox)

sky130 的標準 cell 裡,串疊電晶體共用擴散;Magic 對這種幾何抽出的裝置表示
(合併多腳)與 CDL 的逐一裝置表示,在 netgen 需 OpenLane 特調的 setup 才能
裝置級全比。gate 級比對驗的是 **繞線連線正確性 + cell pin 對應**(P&R signoff
的 LVS 語意);cell 內部一致性由 PDK 的 GDS/CDL 同源保證。裝置級比對 = 已知限制
(docs/todo.md B 段)。已知必要處置(都在 lvs_prep.py):

1. 剝頂層 `VDD VSS` port — magic sky130A tech 的電源命名;CDL 端是隱式 net,
   兩端拓撲等價。
2. 濾 `tapvpwrvgnd` 實例 — 純 well-tie、無電晶體,抽取端不產生實例;
   ORFS 自己的 `REMOVE_CELLS_FOR_LEC` 同款排除。
3. 兩側 cell 砍成空 subckt + netgen `model blackbox on`(空 subckt 視為 blackbox)。

實證(2026-12-13,darwin arm64):`Netlists match uniquely with port errors`
(port errors = pin 順序正規化,非連線差異)。

## DRC 的 deck 差異

ORFS 26Q4 的 sky130hd DRC/LVS 目標走 klayout DSL deck(`.lydrc/.lylvs`)— 需要
完整 klayout CLI(本套件的 wheel 只有 Python 模組;見 docs/external-repos.md §3b
的 B5 缺口)。本 gate 的 DRC/LVS 改走 Magic + netgen × volare sky130A — 這正是
sky130 MPW 的開源 signoff 路徑(README 路線圖 Phase 6 的延伸)。
