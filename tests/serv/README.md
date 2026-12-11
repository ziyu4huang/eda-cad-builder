# SERV 真設計基線(Phase 4)

[SERV](https://github.com/olofk/serv) = bit-serial RV32E CPU(世界最小 RISC-V,
~125 LUT / ~2.1kGE),作為全工具鏈的「真設計」基線,取代玩具 counter fixture。

## 來源與授權

- 來源:https://github.com/olofk/serv,tag **1.4.0**
  (sha `7d9cde4e6ca4f4c84d7512a752a4c187537dd373`,見 vendor/MANIFEST.txt)
- 授權:ISC(`LICENSE-serv` 為原文;rtl/ 各檔頭 SPDX 標記保留)
- 本目錄 rtl/ 為 vendor/src/serv/rtl 的快照(僅 serv.core "core" fileset 的
  17 個檔案);重取用 `tools/vendor.sh`

## 設計頂層

- `serv_rf_top`:SERV + 內建暫存器檔(serv_rf_ram),僅暴露 ibus/dbus/ext 匯流排
  — sim/cocotb gate 的頂層
- `serv_pnr_top`(本目錄 wrapper):`serv_rf_top #(.RESET_STRATEGY("NONE"),
  .WITH_CSR(0))` — 無 reset FF(asap7 trimmed SEQ lib 只有純 DFF)、無 CSR,
  埠數 67 in + 103 out — STA/P&R/ECP5 gate 的頂層

## 測試程式(RV32I,inline 於 TB)

```
00500093  addi x1, x0, 5
00700113  addi x2, x0, 7
002081B3  add  x3, x1, x2   ; x3 = 12
00302023  sw   x3, 0(x0)    ; dbus 寫出 12 → TB 判 PASS
0000006F  jal  x0, 0        ; 自跳迴圈
```

匯流排協議比照 servant_ram(零等待同步 RAM:`ack <= cyc & !ack`、
`rdt <= mem[adr]` 各一拍;TB 以 negedge 相位計算,core 在 posedge 取樣)。

## verify gate 對應

| gate | 頂層 | 工具鏈 |
|---|---|---|
| yosys synth serv | serv_pnr_top | yosys generic synth → json + stat |
| fusesoc serv | tb_serv_smoke | fusesoc → edalize → icarus 執行程式 |
| ECP5 serv | serv_pnr_top | synth_ecp5 → nextpnr-ecp5 → ecppack |
| STA serv | serv_pnr_top | OpenSTA(asap7 trimmed lib)+ SDC → report_checks |
| P&R serv | serv_pnr_top | yosys dfflibmap/abc(asap7 cells)→ OpenROAD 全流程 |
| cocotb serv | serv_rf_top | python TB 直接驅動 serv_rf_top 匯流排執行程式 |
| formal serv_alu | serv_alu | SBY/smtbmc:bool 路徑三模式組合性質 |

formal 性質:`serv_alu` 的 `result_bool` 為純組合(i_buf=0、i_rd_sel=100 時
`o_rd == result_bool`),對 i_bool_op ∈ {00:xor, 01:0, 10:or, 11:and} 各斷言
其布林函數 — 對真 CPU 的 ALU 邏輯做形式驗證(比較/進位路徑帶狀態,不在此 gate)。
