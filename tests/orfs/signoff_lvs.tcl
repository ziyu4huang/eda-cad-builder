# signoff_lvs.tcl — netgen gate 級 LVS(env:LVS_LAY LVS_SCH PDK_NETGEN_SETUP LVS_LOG TOP)
# model blackbox on = 空 subckt 視為 blackbox(lvs_prep.py 已把兩側 cell 砍成空體)
model blackbox on
lvs "$env(LVS_LAY) $env(TOP)" "$env(LVS_SCH) $env(TOP)" $env(PDK_NETGEN_SETUP) $env(LVS_LOG)
