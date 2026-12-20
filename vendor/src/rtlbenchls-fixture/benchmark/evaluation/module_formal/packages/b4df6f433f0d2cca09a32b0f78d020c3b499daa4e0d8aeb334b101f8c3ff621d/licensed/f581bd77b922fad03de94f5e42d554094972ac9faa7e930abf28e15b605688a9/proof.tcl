clear -all
analyze -sv ./input/rtl/async_event_63ab7c689e69577a.v0.v
elaborate -top event_contract -disable_auto_bbox
clock formal_step_clk
set init_file [open ./initial_values.txt w]
puts $init_file {dut_gold.native_event_net_c183715e2133526260cb 1'b0}
puts $init_file {dut_gold._33_ 17'b00000000000000000}
puts $init_file {dut_gold._34_ 17'b00000000000000000}
puts $init_file {dut_gold.native_event_net_1ca2a71d8e4efdba9993 1'b0}
puts $init_file {dut_gold.native_event_net_23c3e4930e391b485866 1'b0}
puts $init_file {dut_gold.native_event_net_2c82ccf45dd56ba1bb5c 1'b0}
puts $init_file {dut_gold.native_event_net_9ea35b17985d03dcb865 1'b1}
puts $init_file {dut_gold.native_event_net_f0c5062b20cf0a15a08b 1'b1}
puts $init_file {dut_gate.native_event_net_c183715e2133526260cb 1'b0}
puts $init_file {dut_gate._33_ 17'b00000000000000000}
puts $init_file {dut_gate._34_ 17'b00000000000000000}
puts $init_file {dut_gate.native_event_net_1ca2a71d8e4efdba9993 1'b0}
puts $init_file {dut_gate.native_event_net_23c3e4930e391b485866 1'b0}
puts $init_file {dut_gate.native_event_net_2c82ccf45dd56ba1bb5c 1'b0}
puts $init_file {dut_gate.native_event_net_9ea35b17985d03dcb865 1'b1}
puts $init_file {dut_gate.native_event_net_f0c5062b20cf0a15a08b 1'b1}
puts $init_file {started 1'b0}
close $init_file
reset -init_state ./initial_values.txt
assume -env {started || initial_relation}
prove -all
