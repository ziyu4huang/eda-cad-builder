# signoff_drc.tcl — ORFS 產出 GDS 的 Magic DRC(sky130A tech;env:GDS_FILE PDK_TECH TOP)
gds read $env(GDS_FILE)
load $env(TOP)
drc check
puts "DRC-VIOLATIONS: [llength [drc listall why]]"
puts "DRC-COUNT: [drc count total]"
