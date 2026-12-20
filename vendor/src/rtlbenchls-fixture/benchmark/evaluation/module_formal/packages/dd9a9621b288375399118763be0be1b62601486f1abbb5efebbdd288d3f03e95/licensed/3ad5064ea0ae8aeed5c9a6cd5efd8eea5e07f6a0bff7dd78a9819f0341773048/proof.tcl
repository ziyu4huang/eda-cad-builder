clear -all
analyze -sv ./input/rtl/async_event_e8b0b135faea41ef.v0.v
elaborate -top event_contract -disable_auto_bbox
clock formal_step_clk
set init_file [open ./initial_values.txt w]
puts $init_file {dut_gold._335_ 8'b00000000}
puts $init_file {dut_gold.native_event_net_76004b1f665f4105a705 1'b0}
puts $init_file {dut_gold._340_ 5'b00000}
puts $init_file {dut_gold._341_ 16'b0000000000000000}
puts $init_file {dut_gold._344_ 16'b0000000000000000}
puts $init_file {dut_gold._346_ 9'b000000000}
puts $init_file {dut_gold._347_ 2'b00}
puts $init_file {dut_gold._349_ 9'b000000000}
puts $init_file {dut_gold._351_ 3'b000}
puts $init_file {dut_gold.native_event_net_1f1ec3ef35cc85120071 1'b0}
puts $init_file {dut_gold._355_ 5'b00000}
puts $init_file {dut_gold._357_ 8'b00000000}
puts $init_file {dut_gold._359_ 8'b00000000}
puts $init_file {dut_gold.native_event_net_fcff06b94cb8e8e0c468 1'b1}
puts $init_file {dut_gold.native_event_net_3fda96d01088a782060e 1'b1}
puts $init_file {dut_gold.native_event_net_48f5227e0f50374ccd93 1'b1}
puts $init_file {dut_gold.native_event_net_4994c6c5e6e40f0d1ea3 1'b1}
puts $init_file {dut_gold.native_event_net_40c0f7bb6f054d9d6fb6 1'b1}
puts $init_file {dut_gold.native_event_net_626699acd6871b9de653 1'b1}
puts $init_file {dut_gold.native_event_net_93bf93e77fdb82297813 1'b1}
puts $init_file {dut_gold.native_event_net_499bd21ec1a66440f105 1'b1}
puts $init_file {dut_gold.native_event_net_0458aefbfb69e0fd53dd 1'b1}
puts $init_file {dut_gold.native_event_net_23760d3008c574defb08 1'b1}
puts $init_file {dut_gold.native_event_net_40add405ea1343f060b7 1'b1}
puts $init_file {dut_gold.native_event_net_b9c662d5b7719554fe06 1'b1}
puts $init_file {dut_gold.native_event_net_5eabcaacaf02694b31c2 1'b1}
puts $init_file {dut_gate._335_ 8'b00000000}
puts $init_file {dut_gate.native_event_net_76004b1f665f4105a705 1'b0}
puts $init_file {dut_gate._340_ 5'b00000}
puts $init_file {dut_gate._341_ 16'b0000000000000000}
puts $init_file {dut_gate._344_ 16'b0000000000000000}
puts $init_file {dut_gate._346_ 9'b000000000}
puts $init_file {dut_gate._347_ 2'b00}
puts $init_file {dut_gate._349_ 9'b000000000}
puts $init_file {dut_gate._351_ 3'b000}
puts $init_file {dut_gate.native_event_net_1f1ec3ef35cc85120071 1'b0}
puts $init_file {dut_gate._355_ 5'b00000}
puts $init_file {dut_gate._357_ 8'b00000000}
puts $init_file {dut_gate._359_ 8'b00000000}
puts $init_file {dut_gate.native_event_net_fcff06b94cb8e8e0c468 1'b1}
puts $init_file {dut_gate.native_event_net_3fda96d01088a782060e 1'b1}
puts $init_file {dut_gate.native_event_net_48f5227e0f50374ccd93 1'b1}
puts $init_file {dut_gate.native_event_net_4994c6c5e6e40f0d1ea3 1'b1}
puts $init_file {dut_gate.native_event_net_40c0f7bb6f054d9d6fb6 1'b1}
puts $init_file {dut_gate.native_event_net_626699acd6871b9de653 1'b1}
puts $init_file {dut_gate.native_event_net_93bf93e77fdb82297813 1'b1}
puts $init_file {dut_gate.native_event_net_499bd21ec1a66440f105 1'b1}
puts $init_file {dut_gate.native_event_net_0458aefbfb69e0fd53dd 1'b1}
puts $init_file {dut_gate.native_event_net_23760d3008c574defb08 1'b1}
puts $init_file {dut_gate.native_event_net_40add405ea1343f060b7 1'b1}
puts $init_file {dut_gate.native_event_net_b9c662d5b7719554fe06 1'b1}
puts $init_file {dut_gate.native_event_net_5eabcaacaf02694b31c2 1'b1}
puts $init_file {started 1'b0}
close $init_file
reset -init_state ./initial_values.txt
assume -env {started || initial_relation}
prove -all
