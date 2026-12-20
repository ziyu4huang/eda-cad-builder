# tests/orfs/ibex/fastroute.tcl — sky130hd/ibex 全域繞線調整
# 內容 = upstream 26Q4 designs/sky130hd/ibex/fastroute.tcl(0.2 layer adjustment 壓 congestion)
set_global_routing_layer_adjustment $::env(MIN_ROUTING_LAYER)-$::env(MAX_ROUTING_LAYER) 0.2

set_routing_layers -clock $::env(MIN_CLK_ROUTING_LAYER)-$::env(MAX_ROUTING_LAYER)
set_routing_layers -signal $::env(MIN_ROUTING_LAYER)-$::env(MAX_ROUTING_LAYER)
