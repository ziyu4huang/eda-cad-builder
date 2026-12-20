clear -all
analyze -sv ./input/rtl/async_event_98fb9e1dcb13d28f.v0.v
elaborate -top event_contract -disable_auto_bbox
clock formal_step_clk
set init_file [open ./initial_values.txt w]
puts $init_file {dut_gold.native_event_net_c183715e2133526260cb 1'b0}
puts $init_file {dut_gold._33_ 32'b00000000000000000000000000000000}
puts $init_file {dut_gold._34_ 32'b00000000000000000000000000000000}
puts $init_file {dut_gold.native_event_net_a900e2ebaba80666bbc9 1'b0}
puts $init_file {dut_gold.native_event_net_fbb5add5aef815c496ab 1'b0}
puts $init_file {dut_gold.native_event_net_cd964deb044e5ab58985 1'b0}
puts $init_file {dut_gold.native_event_net_77430dc2e0b35574fdb3 1'b1}
puts $init_file {dut_gold.native_event_net_8dd1f1e47d6691e37638 1'b1}
puts $init_file {dut_gate.native_event_net_c183715e2133526260cb 1'b0}
puts $init_file {dut_gate._33_ 32'b00000000000000000000000000000000}
puts $init_file {dut_gate._34_ 32'b00000000000000000000000000000000}
puts $init_file {dut_gate.native_event_net_a900e2ebaba80666bbc9 1'b0}
puts $init_file {dut_gate.native_event_net_fbb5add5aef815c496ab 1'b0}
puts $init_file {dut_gate.native_event_net_cd964deb044e5ab58985 1'b0}
puts $init_file {dut_gate.native_event_net_77430dc2e0b35574fdb3 1'b1}
puts $init_file {dut_gate.native_event_net_8dd1f1e47d6691e37638 1'b1}
puts $init_file {started 1'b0}
close $init_file
reset -init_state ./initial_values.txt
assume -env {started || initial_relation}
prove -all
