clear -all
analyze -sv ./input/rtl/async_event_6feacc06823e0f53.v0.v
elaborate -top event_contract -disable_auto_bbox
clock formal_step_clk
set init_file [open ./initial_values.txt w]
puts $init_file {dut_gold._190_ 11'b00000000000}
puts $init_file {dut_gold._192_ 53'b00000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gold._195_ 11'b00000000000}
puts $init_file {dut_gold.native_event_net_584f5f842c242259961b 1'b0}
puts $init_file {dut_gold.native_event_net_deeb9547d39b506ae118 1'b0}
puts $init_file {dut_gold.native_event_net_84d54e460fb63a33bf06 1'b0}
puts $init_file {dut_gold.native_event_net_b99c351d2d07c527bc54 1'b0}
puts $init_file {dut_gold._204_ 64'b0000000000000000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gold._206_ 64'b0000000000000000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gold.native_event_net_f010c4b26c8a3cb7c997 1'b0}
puts $init_file {dut_gold._210_ 3'b000}
puts $init_file {dut_gold.native_event_net_704f14553895a77b7164 1'b0}
puts $init_file {dut_gold._214_ 64'b0000000000000000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gold._216_ 64'b0000000000000000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gold.native_event_net_6cc16458d16b15d02cf0 1'b1}
puts $init_file {dut_gold.native_event_net_622eb99b22a5071c0120 1'b1}
puts $init_file {dut_gold.native_event_net_9e30adc1e3f070fa85b8 1'b1}
puts $init_file {dut_gold.native_event_net_a4d2afe328a14679aada 1'b1}
puts $init_file {dut_gold.native_event_net_73dca1b4394edccf76d1 1'b1}
puts $init_file {dut_gold.native_event_net_2447d74b340dc7f67b36 1'b1}
puts $init_file {dut_gold.native_event_net_7742911f80580b672543 1'b1}
puts $init_file {dut_gold.native_event_net_3793ed5ff59658ff3f5a 1'b1}
puts $init_file {dut_gold.native_event_net_a15bc3af93803430bde6 1'b1}
puts $init_file {dut_gold.native_event_net_f42eaeb4f576209a8d67 1'b1}
puts $init_file {dut_gold.native_event_net_28492d757ed270a1be04 1'b1}
puts $init_file {dut_gold.native_event_net_cc31891ea4bc598b152b 1'b1}
puts $init_file {dut_gold.native_event_net_364ceb03832b74ab8f9a 1'b1}
puts $init_file {dut_gold.native_event_net_718f8ab01f0093aade86 1'b1}
puts $init_file {dut_gate._191_ 11'b00000000000}
puts $init_file {dut_gate._193_ 53'b00000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gate._196_ 11'b00000000000}
puts $init_file {dut_gate.native_event_net_584f5f842c242259961b 1'b0}
puts $init_file {dut_gate.native_event_net_deeb9547d39b506ae118 1'b0}
puts $init_file {dut_gate.native_event_net_84d54e460fb63a33bf06 1'b0}
puts $init_file {dut_gate.native_event_net_b99c351d2d07c527bc54 1'b0}
puts $init_file {dut_gate._205_ 64'b0000000000000000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gate._207_ 64'b0000000000000000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gate.native_event_net_f010c4b26c8a3cb7c997 1'b0}
puts $init_file {dut_gate._211_ 3'b000}
puts $init_file {dut_gate.native_event_net_704f14553895a77b7164 1'b0}
puts $init_file {dut_gate._215_ 64'b0000000000000000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gate._217_ 64'b0000000000000000000000000000000000000000000000000000000000000000}
puts $init_file {dut_gate.native_event_net_6cc16458d16b15d02cf0 1'b1}
puts $init_file {dut_gate.native_event_net_622eb99b22a5071c0120 1'b1}
puts $init_file {dut_gate.native_event_net_9e30adc1e3f070fa85b8 1'b1}
puts $init_file {dut_gate.native_event_net_a4d2afe328a14679aada 1'b1}
puts $init_file {dut_gate.native_event_net_73dca1b4394edccf76d1 1'b1}
puts $init_file {dut_gate.native_event_net_2447d74b340dc7f67b36 1'b1}
puts $init_file {dut_gate.native_event_net_7742911f80580b672543 1'b1}
puts $init_file {dut_gate.native_event_net_3793ed5ff59658ff3f5a 1'b1}
puts $init_file {dut_gate.native_event_net_a15bc3af93803430bde6 1'b1}
puts $init_file {dut_gate.native_event_net_f42eaeb4f576209a8d67 1'b1}
puts $init_file {dut_gate.native_event_net_28492d757ed270a1be04 1'b1}
puts $init_file {dut_gate.native_event_net_cc31891ea4bc598b152b 1'b1}
puts $init_file {dut_gate.native_event_net_364ceb03832b74ab8f9a 1'b1}
puts $init_file {dut_gate.native_event_net_718f8ab01f0093aade86 1'b1}
puts $init_file {started 1'b0}
close $init_file
reset -init_state ./initial_values.txt
assume -env {started || initial_relation}
prove -all
