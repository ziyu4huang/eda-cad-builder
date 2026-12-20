clear -all
analyze -sv ./input/rtl/async_event_841fb18d4a364b8b.v0.v
elaborate -top event_contract -disable_auto_bbox
clock formal_step_clk
set init_file [open ./initial_values.txt w]
puts $init_file {dut_gold.native_event_net_c183715e2133526260cb 1'b0}
puts $init_file {dut_gold.native_event_net_7d13c1ffa39db201dd3c 1'b0}
puts $init_file {dut_gold.native_event_net_5b011290ba8603dc4e92 1'b0}
puts $init_file {dut_gold.native_event_net_a005cd92e1a7a201c271 1'b1}
puts $init_file {dut_gate.native_event_net_c183715e2133526260cb 1'b0}
puts $init_file {dut_gate.native_event_net_7d13c1ffa39db201dd3c 1'b0}
puts $init_file {dut_gate.native_event_net_5b011290ba8603dc4e92 1'b0}
puts $init_file {dut_gate.native_event_net_a005cd92e1a7a201c271 1'b1}
puts $init_file {started 1'b0}
close $init_file
reset -init_state ./initial_values.txt
assume -env {started || initial_relation}
prove -all
