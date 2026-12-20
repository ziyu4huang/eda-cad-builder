clear -all
analyze -sv ./input/rtl/async_event_37b5cdead4b87810.v0.v
elaborate -top event_contract -disable_auto_bbox
clock formal_step_clk
set init_file [open ./initial_values.txt w]
puts $init_file {dut_gold.native_event_net_c183715e2133526260cb 1'b0}
puts $init_file {dut_gold._33_ 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gold._34_ 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gold.native_event_net_8d50c3509a92969ed708 1'b0}
puts $init_file {dut_gold.native_event_net_252044c0488276e47d28 1'b0}
puts $init_file {dut_gold.native_event_net_3d0b50ba6005577cd498 1'b0}
puts $init_file {dut_gold.native_event_net_984474d53c7ca2de3d38 1'b1}
puts $init_file {dut_gold.native_event_net_ed569eb1035db362620f 1'b1}
puts $init_file {dut_gate.native_event_net_c183715e2133526260cb 1'b0}
puts $init_file {dut_gate._35_ 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gate._36_ 128'b00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gate.native_event_net_8d50c3509a92969ed708 1'b0}
puts $init_file {dut_gate.native_event_net_252044c0488276e47d28 1'b0}
puts $init_file {dut_gate.native_event_net_3d0b50ba6005577cd498 1'b0}
puts $init_file {dut_gate.native_event_net_984474d53c7ca2de3d38 1'b1}
puts $init_file {dut_gate.native_event_net_ed569eb1035db362620f 1'b1}
puts $init_file {started 1'b0}
close $init_file
reset -init_state ./initial_values.txt
assume -env {started || initial_relation}
prove -all
