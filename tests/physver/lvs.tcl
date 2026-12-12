# 用法:netgen-lvs -batch source lvs.tcl(環境變數 LVS_SCH / LVS_LOG)
# 慣用簡式:lvs "版圖網表 cell" "原理圖網表 cell" <setup 檔> <輸出 log>
# ⚠️ cell 名不可與 SPICE model 名(此處 nfet)相同 — netgen 把 model 名也註冊成
#    一個 cell(4 ports),同名會被誤判為「port 數不對的 MOSFET」
lvs "nfet.spice nfet_cell" "$::env(LVS_SCH) nfet_cell" "" "$::env(LVS_LOG)"
