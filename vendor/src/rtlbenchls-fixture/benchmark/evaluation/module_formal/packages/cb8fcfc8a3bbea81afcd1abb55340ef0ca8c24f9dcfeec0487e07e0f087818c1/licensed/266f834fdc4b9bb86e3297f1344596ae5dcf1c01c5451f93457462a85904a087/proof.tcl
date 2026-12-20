clear -all
analyze -sv ./input/rtl/async_event_3d6c9be7e1cc7c9a.v0.v
elaborate -top event_contract -disable_auto_bbox
clock formal_step_clk
set init_file [open ./initial_values.txt w]
puts $init_file {dut_gold._21_ 8'b00000000}
puts $init_file {dut_gold.native_event_net_76004b1f665f4105a705 1'b0}
puts $init_file {dut_gold.native_event_net_d8d65a6df0a8130c7ce7 1'b1}
puts $init_file {dut_gold.native_event_net_502b95317c9a3a5fb5c5 1'b1}
puts $init_file {dut_gate._21_ 8'b00000000}
puts $init_file {dut_gate.native_event_net_76004b1f665f4105a705 1'b0}
puts $init_file {dut_gate.native_event_net_d8d65a6df0a8130c7ce7 1'b1}
puts $init_file {dut_gate.native_event_net_502b95317c9a3a5fb5c5 1'b1}
puts $init_file {started 1'b0}
close $init_file
reset -init_state ./initial_values.txt
assume -env {started || initial_relation}
prove -all
