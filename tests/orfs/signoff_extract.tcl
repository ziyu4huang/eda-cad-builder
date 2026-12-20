# signoff_extract.tcl — ORFS 產出 GDS 的 Magic 萃取(LVS 版圖端;env:GDS_FILE PDK_TECH TOP)
# ext2spice lvs 模式;lvs_prep.py 再轉 blackbox(netgen 的 gate 級比對前置)
gds read $env(GDS_FILE)
load $env(TOP)
extract all
ext2spice lvs
ext2spice
quit
