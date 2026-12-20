# tests/physver/nfet_draw.tcl — 用 Magic 內建 SCMOS tech(lambda 單位)畫一顆 nfet
# 不依賴任何 PDK:Gate 以「版圖 → DRC → 萃取 → 網表」閉環為驗證目標,與製程無關
# (sky130 的真 PDK 閉環走 external repo,見 docs/external-repos.md)
tech load scmos
load nfet_cell
box 0 0 21 8
paint ndiff
box 9 -2 12 10
paint poly
box 1 1 5 5
paint ndc
box 15 1 19 5
paint ndc
box 0 0 6 6
paint m1
box 14 0 20 6
paint m1
# 連接埠(LVS 的 pin 對應靠這個;沒有 port 的版圖只能比對裝置連通性)
# label 落在游標 box 上(自動貼到該處的層);port make 作用於游標 box 處的 label。
# G 的 label 放在電晶體上方的純 poly 段(落在電晶體上會被貼到 nfet 層)
box 0 0 6 6
label D
port make
box 9 8 12 10
label G
port make
box 14 0 20 6
label S
port make
save nfet_cell
