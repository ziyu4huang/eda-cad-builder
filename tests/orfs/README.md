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
