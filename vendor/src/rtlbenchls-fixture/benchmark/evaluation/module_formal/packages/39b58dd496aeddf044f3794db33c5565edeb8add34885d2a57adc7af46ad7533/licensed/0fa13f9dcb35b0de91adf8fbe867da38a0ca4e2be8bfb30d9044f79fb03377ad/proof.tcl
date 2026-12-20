clear -all
analyze -sv ./input/rtl/async_event_1c51db94819310fe.v0.v
elaborate -top event_contract -disable_auto_bbox
clock formal_step_clk
set init_file [open ./initial_values.txt w]
puts $init_file {dut_gold._229_ 3'b000}
puts $init_file {dut_gold._230_ 3'b000}
puts $init_file {dut_gold._232_ 8'b00000000}
puts $init_file {dut_gold._233_ 8'b00000000}
puts $init_file {dut_gold._235_ 3'b000}
puts $init_file {dut_gold._236_ 3'b000}
puts $init_file {dut_gold._237_ 3'b000}
puts $init_file {dut_gold._240_ 16'b0000000000000000}
puts $init_file {dut_gold._241_ 16'b0000000000000000}
puts $init_file {dut_gold._242_ 3'b000}
puts $init_file {dut_gold.native_event_net_cd964deb044e5ab58985 1'b0}
puts $init_file {dut_gold.native_event_net_77430dc2e0b35574fdb3 1'b0}
puts $init_file {dut_gold.native_event_net_d5177d4037d9e6604bc5 1'b0}
puts $init_file {dut_gold.native_event_net_cdb789a13b7fc9e6d416 1'b0}
puts $init_file {dut_gold.native_event_net_00bf4c19c7a32fa04ce0 1'b0}
puts $init_file {dut_gold.native_event_net_36ee936e12198063dc08 1'b0}
puts $init_file {dut_gold.native_event_net_d9f6859465585f7f3bad 1'b0}
puts $init_file {dut_gold.native_event_net_866a6cb5454caedb050f 1'b0}
puts $init_file {dut_gold.native_event_net_99294e3f9313d1d965fc 1'b0}
puts $init_file {dut_gold.native_event_net_1f5d1ad7320564338094 1'b0}
puts $init_file {dut_gold.native_event_net_ed94dd20e0bd550f652d 1'b0}
puts $init_file {dut_gold.native_event_net_0ede84f472d66882a2e2 1'b0}
puts $init_file {dut_gold.native_event_net_df808c55d28291c4f36f 1'b0}
puts $init_file {dut_gold.native_event_net_b39e0760c4477e592193 1'b0}
puts $init_file {dut_gold.native_event_net_b879cb70352e252659e0 1'b1}
puts $init_file {dut_gold.native_event_net_2c1ff72ca135722e612f 1'b1}
puts $init_file {dut_gold.native_event_net_0888160b924f137e1e68 1'b1}
puts $init_file {dut_gold.native_event_net_70923ca4bb4b1562f4e5 1'b1}
puts $init_file {dut_gold.native_event_net_d0a065ff2a0841be1657 1'b1}
puts $init_file {dut_gold.native_event_net_9e8070ccf8dd49c02b40 1'b1}
puts $init_file {dut_gold.native_event_net_a08e5c125e43a8bf982c 1'b1}
puts $init_file {dut_gold.native_event_net_1ee554804818f4d17dab 1'b1}
puts $init_file {dut_gate._231_ 3'b000}
puts $init_file {dut_gate._232_ 3'b000}
puts $init_file {dut_gate._234_ 8'b00000000}
puts $init_file {dut_gate._235_ 8'b00000000}
puts $init_file {dut_gate._237_ 3'b000}
puts $init_file {dut_gate._238_ 3'b000}
puts $init_file {dut_gate._239_ 3'b000}
puts $init_file {dut_gate._242_ 16'b0000000000000000}
puts $init_file {dut_gate._243_ 16'b0000000000000000}
puts $init_file {dut_gate._244_ 3'b000}
puts $init_file {dut_gate.native_event_net_cd964deb044e5ab58985 1'b0}
puts $init_file {dut_gate.native_event_net_77430dc2e0b35574fdb3 1'b0}
puts $init_file {dut_gate.native_event_net_d5177d4037d9e6604bc5 1'b0}
puts $init_file {dut_gate.native_event_net_cdb789a13b7fc9e6d416 1'b0}
puts $init_file {dut_gate.native_event_net_00bf4c19c7a32fa04ce0 1'b0}
puts $init_file {dut_gate.native_event_net_36ee936e12198063dc08 1'b0}
puts $init_file {dut_gate.native_event_net_d9f6859465585f7f3bad 1'b0}
puts $init_file {dut_gate.native_event_net_866a6cb5454caedb050f 1'b0}
puts $init_file {dut_gate.native_event_net_99294e3f9313d1d965fc 1'b0}
puts $init_file {dut_gate.native_event_net_1f5d1ad7320564338094 1'b0}
puts $init_file {dut_gate.native_event_net_ed94dd20e0bd550f652d 1'b0}
puts $init_file {dut_gate.native_event_net_0ede84f472d66882a2e2 1'b0}
puts $init_file {dut_gate.native_event_net_df808c55d28291c4f36f 1'b0}
puts $init_file {dut_gate.native_event_net_b39e0760c4477e592193 1'b0}
puts $init_file {dut_gate.native_event_net_b879cb70352e252659e0 1'b1}
puts $init_file {dut_gate.native_event_net_2c1ff72ca135722e612f 1'b1}
puts $init_file {dut_gate.native_event_net_0888160b924f137e1e68 1'b1}
puts $init_file {dut_gate.native_event_net_70923ca4bb4b1562f4e5 1'b1}
puts $init_file {dut_gate.native_event_net_d0a065ff2a0841be1657 1'b1}
puts $init_file {dut_gate.native_event_net_9e8070ccf8dd49c02b40 1'b1}
puts $init_file {dut_gate.native_event_net_a08e5c125e43a8bf982c 1'b1}
puts $init_file {dut_gate.native_event_net_1ee554804818f4d17dab 1'b1}
puts $init_file {started 1'b0}
close $init_file
reset -init_state ./initial_values.txt
assume -env {started || initial_relation}
prove -all
