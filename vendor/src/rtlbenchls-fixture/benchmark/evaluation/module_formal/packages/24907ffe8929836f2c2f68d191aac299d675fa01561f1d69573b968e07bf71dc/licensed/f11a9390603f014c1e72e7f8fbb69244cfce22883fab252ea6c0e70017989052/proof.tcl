clear -all
analyze -sv ./input/rtl/async_event_ad6a337e7c2d05aa.v0.v
elaborate -top event_contract -disable_auto_bbox
clock formal_step_clk
set init_file [open ./initial_values.txt w]
puts $init_file {dut_gold.event_source_state 64'b0000000000000000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gold._51_ 16'b0000000000000000}
puts $init_file {dut_gold._54_ 16'b0000000000000000}
puts $init_file {dut_gold._56_ 16'b0000000000000000}
puts $init_file {dut_gold._57_ 16'b0000000000000000}
puts $init_file {dut_gold.native_event_net_8bfe82e570ffa209648b 1'b1}
puts $init_file {dut_gold.native_event_net_4f84c3775f6c28312bb2 1'b1}
puts $init_file {dut_gold.native_event_net_65024dd73560bbf7ad55 1'b1}
puts $init_file {dut_gold.native_event_net_f69144517c18df1a7f27 1'b1}
puts $init_file {dut_gate.event_source_state 64'b0000000000000000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gate._51_ 16'b0000000000000000}
puts $init_file {dut_gate._54_ 16'b0000000000000000}
puts $init_file {dut_gate._56_ 16'b0000000000000000}
puts $init_file {dut_gate._57_ 16'b0000000000000000}
puts $init_file {dut_gate.native_event_net_8bfe82e570ffa209648b 1'b1}
puts $init_file {dut_gate.native_event_net_4f84c3775f6c28312bb2 1'b1}
puts $init_file {dut_gate.native_event_net_65024dd73560bbf7ad55 1'b1}
puts $init_file {dut_gate.native_event_net_f69144517c18df1a7f27 1'b1}
puts $init_file {started 1'b0}
close $init_file
reset -init_state ./initial_values.txt
assume -env {started || initial_relation}
prove -all
