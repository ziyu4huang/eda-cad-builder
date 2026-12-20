clear -all
analyze -sv ./input/rtl/async_event_870dc8f93a1daf51.v0.v
elaborate -top event_contract -disable_auto_bbox
clock formal_step_clk
set init_file [open ./initial_values.txt w]
puts $init_file {dut_gold.native_event_net_0c7bcd1dc7d984bd71de 1'b0}
puts $init_file {dut_gold.native_event_net_7d13c1ffa39db201dd3c 1'b1}
puts $init_file {dut_gate.native_event_net_0c7bcd1dc7d984bd71de 1'b0}
puts $init_file {dut_gate.native_event_net_7d13c1ffa39db201dd3c 1'b1}
puts $init_file {started 1'b0}
close $init_file
reset -init_state ./initial_values.txt
assume -env {started || initial_relation}
prove -all
