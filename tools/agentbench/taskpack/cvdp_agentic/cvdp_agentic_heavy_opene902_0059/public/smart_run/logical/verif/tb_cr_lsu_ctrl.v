`timescale 1ns/1ps

module tb_cr_lsu_ctrl;

  // Inputs (all reg)
  reg          bmu_lsu_acc_err;
  reg          bmu_lsu_bstack_chk_fail;
  reg          bmu_lsu_data_vld;
  reg          bmu_lsu_grnt;
  reg          bmu_lsu_trans_cmplt;
  reg          cpurst_b;
  reg          dp_ctrl_misalign;
  reg          iu_lsu_ex_data_sel;
  reg          iu_lsu_ex_sel;
  reg          iu_lsu_ex_store;
  reg          iu_lsu_oper_mux_en;
  reg          iu_lsu_stall_without_hready;
  reg          iu_lsu_wb_ldst;
  reg          iu_lsu_wb_load;
  reg          iu_lsu_wb_store;
  reg          iu_yy_xx_flush;
  reg          sm_clk;
  reg          unalign_ctrl_not_last_beat;
  reg          unalign_ctrl_stall;
  reg          unalign_xx_split_on;

  // Outputs (all wire)
  wire         ctrl_dp_ldst_info_buf_reuse;
  wire         ctrl_dp_ldst_req_grnt;
  wire         ctrl_dp_store_buffer_updt;
  wire         ctrl_top_req_en;
  wire         lsu_bmu_addr_check_fail;
  wire         lsu_bmu_idle;
  wire         lsu_bmu_req;
  wire         lsu_bmu_req_without_cmplt;
  wire         lsu_bmu_sg_chk_fail;
  wire         lsu_bmu_wfd1;
  wire         lsu_had_addr_vld;
  wire         lsu_had_ex_cmplt;
  wire         lsu_inst_store;
  wire         lsu_iu_data_vld;
  wire  [4:0]  lsu_iu_expt_vec;
  wire         lsu_iu_expt_vld;
  wire         lsu_iu_fast_retire;
  wire         lsu_iu_req;
  wire         lsu_iu_stall;
  wire         lsu_iu_stall_noinput;
  wire         lsu_iu_wb_acc_err;
  wire         lsu_iu_wb_bstack_chk_fail;
  wire         lsu_iu_wb_cmplt;
  wire         lsu_iu_wb_data_vld;
  wire         lsu_iu_wfd;

  // Instantiate DUT
  cr_lsu_ctrl dut (
    .bmu_lsu_acc_err           (bmu_lsu_acc_err),
    .bmu_lsu_bstack_chk_fail   (bmu_lsu_bstack_chk_fail),
    .bmu_lsu_data_vld          (bmu_lsu_data_vld),
    .bmu_lsu_grnt              (bmu_lsu_grnt),
    .bmu_lsu_trans_cmplt       (bmu_lsu_trans_cmplt),
    .cpurst_b                  (cpurst_b),
    .dp_ctrl_misalign          (dp_ctrl_misalign),
    .iu_lsu_ex_data_sel        (iu_lsu_ex_data_sel),
    .iu_lsu_ex_sel             (iu_lsu_ex_sel),
    .iu_lsu_ex_store           (iu_lsu_ex_store),
    .iu_lsu_oper_mux_en        (iu_lsu_oper_mux_en),
    .iu_lsu_stall_without_hready(iu_lsu_stall_without_hready),
    .iu_lsu_wb_ldst            (iu_lsu_wb_ldst),
    .iu_lsu_wb_load            (iu_lsu_wb_load),
    .iu_lsu_wb_store           (iu_lsu_wb_store),
    .iu_yy_xx_flush            (iu_yy_xx_flush),
    .sm_clk                    (sm_clk),
    .unalign_ctrl_not_last_beat(unalign_ctrl_not_last_beat),
    .unalign_ctrl_stall        (unalign_ctrl_stall),
    .unalign_xx_split_on       (unalign_xx_split_on),
    .ctrl_dp_ldst_info_buf_reuse(ctrl_dp_ldst_info_buf_reuse),
    .ctrl_dp_ldst_req_grnt     (ctrl_dp_ldst_req_grnt),
    .ctrl_dp_store_buffer_updt (ctrl_dp_store_buffer_updt),
    .ctrl_top_req_en           (ctrl_top_req_en),
    .lsu_bmu_addr_check_fail   (lsu_bmu_addr_check_fail),
    .lsu_bmu_idle              (lsu_bmu_idle),
    .lsu_bmu_req               (lsu_bmu_req),
    .lsu_bmu_req_without_cmplt (lsu_bmu_req_without_cmplt),
    .lsu_bmu_sg_chk_fail       (lsu_bmu_sg_chk_fail),
    .lsu_bmu_wfd1              (lsu_bmu_wfd1),
    .lsu_had_addr_vld          (lsu_had_addr_vld),
    .lsu_had_ex_cmplt          (lsu_had_ex_cmplt),
    .lsu_inst_store            (lsu_inst_store),
    .lsu_iu_data_vld           (lsu_iu_data_vld),
    .lsu_iu_expt_vec           (lsu_iu_expt_vec),
    .lsu_iu_expt_vld           (lsu_iu_expt_vld),
    .lsu_iu_fast_retire        (lsu_iu_fast_retire),
    .lsu_iu_req                (lsu_iu_req),
    .lsu_iu_stall              (lsu_iu_stall),
    .lsu_iu_stall_noinput      (lsu_iu_stall_noinput),
    .lsu_iu_wb_acc_err         (lsu_iu_wb_acc_err),
    .lsu_iu_wb_bstack_chk_fail (lsu_iu_wb_bstack_chk_fail),
    .lsu_iu_wb_cmplt           (lsu_iu_wb_cmplt),
    .lsu_iu_wb_data_vld        (lsu_iu_wb_data_vld),
    .lsu_iu_wfd                (lsu_iu_wfd)
  );

  // Clock generation
  initial begin
    sm_clk = 0;
    forever #5 sm_clk = ~sm_clk; 
  end

  // Reset sequence
  task reset_dut;
  begin
    cpurst_b = 0;
    @(posedge sm_clk);
    @(posedge sm_clk);
    #20;
    cpurst_b = 1;
    @(posedge sm_clk);
    @(posedge sm_clk);
  end
  endtask

  // Test case 1: Basic request granted and fast retire (aligned load)
  task test_basic_fast_retire;
  begin
    $display("Test 1 Basic request granted and fast retire");
    reset_dut;
    iu_lsu_ex_data_sel = 1;
    iu_lsu_ex_sel = 1;
    iu_lsu_ex_store = 0;  
    iu_lsu_oper_mux_en = 1;
    iu_lsu_stall_without_hready = 0;
    iu_lsu_wb_ldst = 0;
    iu_lsu_wb_load = 1;
    iu_lsu_wb_store = 0;
    dp_ctrl_misalign = 0;
    bmu_lsu_grnt = 1;
    bmu_lsu_trans_cmplt = 1;
    bmu_lsu_data_vld = 1;
    bmu_lsu_acc_err = 0;
    bmu_lsu_bstack_chk_fail = 0;
    iu_yy_xx_flush = 0;
    unalign_ctrl_not_last_beat = 0;
    unalign_ctrl_stall = 0;
    unalign_xx_split_on = 0;

    @(posedge sm_clk);
    $display("lsu_bmu_req %b lsu_iu_req %b lsu_iu_fast_retire %b lsu_bmu_idle %b",
              lsu_bmu_req, lsu_iu_req, lsu_iu_fast_retire, lsu_bmu_idle);
    #10;
  end
  endtask

  // Test case 2: Load-store instruction buffer reuse
  task test_ctrl_dp_ldst_info_buf_reuse_behavior;
  begin
    $display("Test 2 Load-store instruction buffer reuse");
    reset_dut;
    iu_lsu_ex_data_sel = 1; 
    iu_lsu_ex_sel = 0;
    iu_lsu_ex_store = 0;  
    iu_lsu_oper_mux_en = 0;
    iu_lsu_stall_without_hready = 0; 
    iu_lsu_wb_ldst = 1; 
    iu_lsu_wb_load = 0;
    iu_lsu_wb_store = 1;
    dp_ctrl_misalign = 0; 
    bmu_lsu_grnt = 1; 
    bmu_lsu_trans_cmplt = 1; 
    bmu_lsu_data_vld = 0;
    bmu_lsu_acc_err = 1;
    bmu_lsu_bstack_chk_fail = 0;
    iu_yy_xx_flush = 0;
    unalign_ctrl_not_last_beat = 0;
    unalign_ctrl_stall = 0;
    unalign_xx_split_on = 0;

    @(posedge sm_clk);
    $display("cur_state = %d , ctrl_dp_ldst_info_buf_reuse = %d ",dut.cur_state , ctrl_dp_ldst_info_buf_reuse);

    #10;
  end
  endtask

  // Test case 3: Store Buffer Update with new instruction
  task test_ctrl_dp_store_buffer_updt_behavior;
  begin
    $display("Test 3 Store Buffer Update with new instruction");
    reset_dut;
    iu_lsu_ex_data_sel = 1; 
    iu_lsu_ex_sel = 0;
    iu_lsu_ex_store = 1;  
    iu_lsu_oper_mux_en = 1;
    iu_lsu_stall_without_hready = 0; 
    iu_lsu_wb_ldst = 0; 
    iu_lsu_wb_load = 0;
    iu_lsu_wb_store = 1;
    dp_ctrl_misalign = 0; 
    bmu_lsu_grnt = 1; 
    bmu_lsu_trans_cmplt = 1; 
    bmu_lsu_data_vld = 0;
    bmu_lsu_acc_err = 0;
    bmu_lsu_bstack_chk_fail = 0;
    iu_yy_xx_flush = 0;
    unalign_ctrl_not_last_beat = 0;
    unalign_ctrl_stall = 0;
    unalign_xx_split_on = 0;

    @(posedge sm_clk);
    $display("cur_state = %d , ctrl_dp_store_buffer_updt = %d ",dut.cur_state , ctrl_dp_store_buffer_updt);

    #10;
  end
  endtask

  // Test case 4: Load Data Valid Signal to IU
  task test_lsu_iu_data_vld;
  begin
    $display("Test 4 Load Data Valid Signal to IU");
    reset_dut;
    iu_lsu_ex_data_sel = 1; 
    iu_lsu_ex_sel = 0; 
    iu_lsu_ex_store = 1; 
    iu_lsu_oper_mux_en = 1;
    iu_lsu_stall_without_hready = 0; 
    iu_lsu_wb_ldst = 0; 
    iu_lsu_wb_load = 0;
    iu_lsu_wb_store = 1;
    dp_ctrl_misalign = 0; 
    bmu_lsu_grnt = 1; 
    bmu_lsu_trans_cmplt = 1; 
    bmu_lsu_data_vld = 1;
    bmu_lsu_acc_err = 0;
    bmu_lsu_bstack_chk_fail = 0;
    iu_yy_xx_flush = 0;
    unalign_ctrl_not_last_beat = 0;
    unalign_ctrl_stall = 0;
    unalign_xx_split_on = 1;

    @(posedge sm_clk);
    @(posedge sm_clk);
    $display("cur_state = %d , lsu_iu_data_vld = %d ",dut.cur_state , lsu_iu_data_vld);

    #10;
  end
  endtask

  // Test case 5: Valid Exception during Load Store Operation
  task test_lsu_iu_expt_vld;
  begin
    $display("Test 5 Valid Exception during Load Store Operation");
    reset_dut;
    iu_lsu_ex_data_sel = 1; 
    iu_lsu_ex_sel = 0; 
    iu_lsu_ex_store = 1; 
    iu_lsu_oper_mux_en = 1;
    iu_lsu_stall_without_hready = 0; 
    iu_lsu_wb_ldst = 0; 
    iu_lsu_wb_load = 0;
    iu_lsu_wb_store = 1;
    dp_ctrl_misalign = 0; 
    bmu_lsu_grnt = 1; 
    bmu_lsu_trans_cmplt = 1; 
    bmu_lsu_data_vld = 1;
    bmu_lsu_acc_err = 1; 
    bmu_lsu_bstack_chk_fail = 0;
    iu_yy_xx_flush = 0;
    unalign_ctrl_not_last_beat = 0;
    unalign_ctrl_stall = 0;
    unalign_xx_split_on = 1;

    @(posedge sm_clk);
    @(posedge sm_clk);
    $display("cur_state = %d , lsu_iu_expt_vld = %d ",dut.cur_state , lsu_iu_expt_vld);

    #10;
  end
  endtask
  
  // Test case 6: Valid Hardware Assisted Debug Address Available
  task test_lsu_had_addr_vld;
  begin
    $display("Test 6 Valid Hardware Assisted Debug Address Available");
    reset_dut;
    iu_lsu_ex_data_sel = 1; 
    iu_lsu_ex_sel = 0; 
    iu_lsu_ex_store = 1; 
    iu_lsu_oper_mux_en = 1;
    iu_lsu_stall_without_hready = 0; 
    iu_lsu_wb_ldst = 0; 
    iu_lsu_wb_load = 0;
    iu_lsu_wb_store = 1;
    dp_ctrl_misalign = 0; 
    bmu_lsu_grnt = 1; 
    bmu_lsu_trans_cmplt = 1; 
    bmu_lsu_data_vld = 1;
    bmu_lsu_acc_err = 1; 
    bmu_lsu_bstack_chk_fail = 0;
    iu_yy_xx_flush = 0;
    unalign_ctrl_not_last_beat = 0;
    unalign_ctrl_stall = 0;
    unalign_xx_split_on = 1;

    @(posedge sm_clk);
    $display("cur_state = %d , lsu_had_addr_vld = %d ",dut.cur_state , lsu_had_addr_vld);

    #10;
  end
  endtask

  initial begin
    test_basic_fast_retire;
    test_ctrl_dp_ldst_info_buf_reuse_behavior;
    test_ctrl_dp_store_buffer_updt_behavior;
    test_lsu_iu_data_vld;
    test_lsu_iu_expt_vld;
    test_lsu_had_addr_vld;
    $display("All tests completed");
    $finish;
  end

endmodule

