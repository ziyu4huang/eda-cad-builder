clear -all
analyze -sv ./input/rtl/async_event_a7cc02ea1ca60c66.v0.v
elaborate -top event_contract -disable_auto_bbox
clock formal_step_clk
set init_file [open ./initial_values.txt w]
puts $init_file {dut_gold._321_ 2'b00}
puts $init_file {dut_gold._323_ 5'b00000}
puts $init_file {dut_gold._324_ 5'b00000}
puts $init_file {dut_gold.native_event_net_d8d65a6df0a8130c7ce7 1'b0}
puts $init_file {dut_gold._327_ 4'b0000}
puts $init_file {dut_gold.native_event_net_68a98ed8fe84a1873605 1'b0}
puts $init_file {dut_gold._331_ 2'b00}
puts $init_file {dut_gold._332_ 2'b00}
puts $init_file {dut_gold._334_ 4'b0000}
puts $init_file {dut_gold._335_ 12'b000000000000}
puts $init_file {dut_gold._336_ 12'b000000000000}
puts $init_file {dut_gold._338_ 3'b000}
puts $init_file {dut_gold._339_ 3'b000}
puts $init_file {dut_gold._341_ 8'b00000000}
puts $init_file {dut_gold._342_ 8'b00000000}
puts $init_file {dut_gold._344_ 2'b00}
puts $init_file {dut_gold.native_event_net_1f5d1ad7320564338094 1'b0}
puts $init_file {dut_gold.native_event_net_ed94dd20e0bd550f652d 1'b0}
puts $init_file {dut_gold.native_event_net_0ede84f472d66882a2e2 1'b0}
puts $init_file {dut_gold.native_event_net_df808c55d28291c4f36f 1'b0}
puts $init_file {dut_gold.native_event_net_b39e0760c4477e592193 1'b0}
puts $init_file {dut_gold.native_event_net_b879cb70352e252659e0 1'b0}
puts $init_file {dut_gold.native_event_net_2c1ff72ca135722e612f 1'b0}
puts $init_file {dut_gold.native_event_net_0888160b924f137e1e68 1'b0}
puts $init_file {dut_gold.native_event_net_70923ca4bb4b1562f4e5 1'b1}
puts $init_file {dut_gold.native_event_net_d0a065ff2a0841be1657 1'b1}
puts $init_file {dut_gold.native_event_net_9e8070ccf8dd49c02b40 1'b1}
puts $init_file {dut_gold.native_event_net_a08e5c125e43a8bf982c 1'b1}
puts $init_file {dut_gold.native_event_net_1ee554804818f4d17dab 1'b1}
puts $init_file {dut_gold.native_event_net_06cf9b2db2635665d613 1'b1}
puts $init_file {dut_gold.native_event_net_dbbd04bc05182d99a213 1'b1}
puts $init_file {dut_gold.native_event_net_b2b84e2ed4d614ee26d7 1'b1}
puts $init_file {dut_gate._322_ 2'b00}
puts $init_file {dut_gate._324_ 5'b00000}
puts $init_file {dut_gate._325_ 5'b00000}
puts $init_file {dut_gate.native_event_net_d8d65a6df0a8130c7ce7 1'b0}
puts $init_file {dut_gate._328_ 4'b0000}
puts $init_file {dut_gate.native_event_net_68a98ed8fe84a1873605 1'b0}
puts $init_file {dut_gate._332_ 2'b00}
puts $init_file {dut_gate._333_ 2'b00}
puts $init_file {dut_gate._335_ 4'b0000}
puts $init_file {dut_gate._336_ 12'b000000000000}
puts $init_file {dut_gate._337_ 12'b000000000000}
puts $init_file {dut_gate._339_ 3'b000}
puts $init_file {dut_gate._340_ 3'b000}
puts $init_file {dut_gate._342_ 8'b00000000}
puts $init_file {dut_gate._343_ 8'b00000000}
puts $init_file {dut_gate._345_ 2'b00}
puts $init_file {dut_gate.native_event_net_1f5d1ad7320564338094 1'b0}
puts $init_file {dut_gate.native_event_net_ed94dd20e0bd550f652d 1'b0}
puts $init_file {dut_gate.native_event_net_0ede84f472d66882a2e2 1'b0}
puts $init_file {dut_gate.native_event_net_df808c55d28291c4f36f 1'b0}
puts $init_file {dut_gate.native_event_net_b39e0760c4477e592193 1'b0}
puts $init_file {dut_gate.native_event_net_b879cb70352e252659e0 1'b0}
puts $init_file {dut_gate.native_event_net_2c1ff72ca135722e612f 1'b0}
puts $init_file {dut_gate.native_event_net_0888160b924f137e1e68 1'b0}
puts $init_file {dut_gate.native_event_net_70923ca4bb4b1562f4e5 1'b1}
puts $init_file {dut_gate.native_event_net_d0a065ff2a0841be1657 1'b1}
puts $init_file {dut_gate.native_event_net_9e8070ccf8dd49c02b40 1'b1}
puts $init_file {dut_gate.native_event_net_a08e5c125e43a8bf982c 1'b1}
puts $init_file {dut_gate.native_event_net_1ee554804818f4d17dab 1'b1}
puts $init_file {dut_gate.native_event_net_06cf9b2db2635665d613 1'b1}
puts $init_file {dut_gate.native_event_net_dbbd04bc05182d99a213 1'b1}
puts $init_file {dut_gate.native_event_net_b2b84e2ed4d614ee26d7 1'b1}
puts $init_file {started 1'b0}
close $init_file
reset -init_state ./initial_values.txt
assume -env {started || initial_relation}
prove -all
