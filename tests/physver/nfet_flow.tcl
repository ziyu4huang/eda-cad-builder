# 接在 nfet_draw.tcl / nfet_bad.tcl 之後(stdin 串接):DRC → 萃取 → SPICE → GDS → 讀回
drc check
drc catchat
puts "DRC_TYPES=[llength [drc listall why]]"
foreach e [drc listall why] { puts "DRC_WHY: $e" }
select top cell
extract all
ext2spice lvs
ext2spice cthresh 0
ext2spice -o nfet.spice
# GDS 讀回:先清掉磁碟上的 .mag/.ext,只從 GDS 重建 cell 再萃取 — 萃出的電晶體
# 只可能來自 GDS
gds write nfet_cell.gds
file delete nfet_cell.mag nfet_cell.ext
cellname delete nfet_cell
gds read nfet_cell.gds
load nfet_cell
select top cell
extract all
quit -noprompt
