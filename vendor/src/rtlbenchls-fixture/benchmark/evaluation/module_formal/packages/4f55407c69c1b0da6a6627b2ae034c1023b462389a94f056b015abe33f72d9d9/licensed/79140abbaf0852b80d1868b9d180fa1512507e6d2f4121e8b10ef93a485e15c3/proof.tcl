clear -all
analyze -sv ./input/rtl/async_event_7302540edc13fc50.v0.v
elaborate -top event_contract -disable_auto_bbox
clock formal_step_clk
set init_file [open ./initial_values.txt w]
puts $init_file {dut_gold._21_ 27'b000000000000000000000000000}
puts $init_file {dut_gold._24_ 29'b00000000000000000000000000000}
puts $init_file {dut_gold._25_ 29'b00000000000000000000000000000}
puts $init_file {dut_gold._26_ 27'b000000000000000000000000000}
puts $init_file {dut_gold.native_event_net_902f6c558d6ae4656b8b 1'b0}
puts $init_file {dut_gold.native_event_net_20c507073dcae9e1e5d6 1'b0}
puts $init_file {dut_gold.native_event_net_7e0414b5cde4f84c192b 1'b1}
puts $init_file {dut_gold.native_event_net_0cd425c2901bf86e9058 1'b1}
puts $init_file {dut_gate._21_ 27'b000000000000000000000000000}
puts $init_file {dut_gate._24_ 29'b00000000000000000000000000000}
puts $init_file {dut_gate._25_ 29'b00000000000000000000000000000}
puts $init_file {dut_gate._26_ 27'b000000000000000000000000000}
puts $init_file {dut_gate.native_event_net_902f6c558d6ae4656b8b 1'b0}
puts $init_file {dut_gate.native_event_net_20c507073dcae9e1e5d6 1'b0}
puts $init_file {dut_gate.native_event_net_7e0414b5cde4f84c192b 1'b1}
puts $init_file {dut_gate.native_event_net_0cd425c2901bf86e9058 1'b1}
puts $init_file {started 1'b0}
close $init_file
reset -init_state ./initial_values.txt
assume -env {started || initial_relation}
prove -all
