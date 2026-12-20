`timescale 1ns/1ps

module tb_cr_bmu_dbus_if;
  // DUT Inputs
  reg           biu_bmu_dbus_acc_err;
  reg   [31:0]  biu_bmu_dbus_data;
  reg           biu_bmu_dbus_data_vld;
  reg           biu_bmu_dbus_grnt;
  reg           biu_bmu_dbus_trans_cmplt;
  reg           cp0_yy_machine_mode_aft_dbg;
  reg           cpurst_b;
  reg           deny_clk;
  reg           iahbl_bmu_dbus_acc_err;
  reg   [31:0]  iahbl_bmu_dbus_data;
  reg           iahbl_bmu_dbus_data_vld;
  reg           iahbl_bmu_dbus_grnt;
  reg           iahbl_bmu_dbus_trans_cmplt;
  reg   [31:0]  lsu_bmu_addr;
  reg           lsu_bmu_addr_check_fail;
  reg           lsu_bmu_idle;
  reg   [3 :0]  lsu_bmu_prot;
  reg           lsu_bmu_req;
  reg           lsu_bmu_req_without_cmplt;
  reg           lsu_bmu_sg_chk_fail;
  reg   [1 :0]  lsu_bmu_size;
  reg           lsu_bmu_store_error;
  reg   [31:0]  lsu_bmu_wdata;
  reg           lsu_bmu_wfd1;
  reg           lsu_bmu_write;
  reg   [11:0]  pad_bmu_iahbl_base;
  reg   [11:0]  pad_bmu_iahbl_mask;
  reg           pmp_bmu_dbus_acc_deny;
  reg           tcipif_bmu_dbus_acc_err;
  reg   [31:0]  tcipif_bmu_dbus_data;
  reg           tcipif_bmu_dbus_data_vld;
  reg           tcipif_bmu_dbus_grnt;
  reg           tcipif_bmu_dbus_trans_cmplt;

  // DUT Outputs
  wire          bmu_biu_dbus_acc_deny;
  wire  [31:0]  bmu_biu_dbus_addr;
  wire          bmu_biu_dbus_chk_fail;
  wire  [3 :0]  bmu_biu_dbus_prot;
  wire          bmu_biu_dbus_req;
  wire          bmu_biu_dbus_req_without_cmplt;
  wire  [1 :0]  bmu_biu_dbus_size;
  wire  [31:0]  bmu_biu_dbus_wdata;
  wire          bmu_biu_dbus_write;
  wire          bmu_iahbl_dbus_acc_deny;
  wire  [31:0]  bmu_iahbl_dbus_addr;
  wire          bmu_iahbl_dbus_chk_fail;
  wire  [3 :0]  bmu_iahbl_dbus_prot;
  wire          bmu_iahbl_dbus_req;
  wire          bmu_iahbl_dbus_req_without_cmplt;
  wire  [1 :0]  bmu_iahbl_dbus_size;
  wire  [31:0]  bmu_iahbl_dbus_wdata;
  wire          bmu_iahbl_dbus_write;
  wire          bmu_lsu_acc_err;
  wire          bmu_lsu_bstack_chk_fail;
  wire  [31:0]  bmu_lsu_data;
  wire          bmu_lsu_data_vld;
  wire          bmu_lsu_grnt;
  wire          bmu_lsu_trans_cmplt;
  wire          bmu_tcipif_dbus_acc_deny;
  wire  [31:0]  bmu_tcipif_dbus_addr;
  wire          bmu_tcipif_dbus_chk_fail;
  wire          bmu_tcipif_dbus_req;
  wire  [1 :0]  bmu_tcipif_dbus_size;
  wire          bmu_tcipif_dbus_supv_mode;
  wire  [31:0]  bmu_tcipif_dbus_wdata;
  wire          bmu_tcipif_dbus_write;
  wire          dbus_deny_clk_en;

  // Instantiate DUT
  cr_bmu_dbus_if dut (
    .biu_bmu_dbus_acc_err(biu_bmu_dbus_acc_err),
    .biu_bmu_dbus_data(biu_bmu_dbus_data),
    .biu_bmu_dbus_data_vld(biu_bmu_dbus_data_vld),
    .biu_bmu_dbus_grnt(biu_bmu_dbus_grnt),
    .biu_bmu_dbus_trans_cmplt(biu_bmu_dbus_trans_cmplt),
    .bmu_biu_dbus_acc_deny(bmu_biu_dbus_acc_deny),
    .bmu_biu_dbus_addr(bmu_biu_dbus_addr),
    .bmu_biu_dbus_chk_fail(bmu_biu_dbus_chk_fail),
    .bmu_biu_dbus_prot(bmu_biu_dbus_prot),
    .bmu_biu_dbus_req(bmu_biu_dbus_req),
    .bmu_biu_dbus_req_without_cmplt(bmu_biu_dbus_req_without_cmplt),
    .bmu_biu_dbus_size(bmu_biu_dbus_size),
    .bmu_biu_dbus_wdata(bmu_biu_dbus_wdata),
    .bmu_biu_dbus_write(bmu_biu_dbus_write),
    .bmu_iahbl_dbus_acc_deny(bmu_iahbl_dbus_acc_deny),
    .bmu_iahbl_dbus_addr(bmu_iahbl_dbus_addr),
    .bmu_iahbl_dbus_chk_fail(bmu_iahbl_dbus_chk_fail),
    .bmu_iahbl_dbus_prot(bmu_iahbl_dbus_prot),
    .bmu_iahbl_dbus_req(bmu_iahbl_dbus_req),
    .bmu_iahbl_dbus_req_without_cmplt(bmu_iahbl_dbus_req_without_cmplt),
    .bmu_iahbl_dbus_size(bmu_iahbl_dbus_size),
    .bmu_iahbl_dbus_wdata(bmu_iahbl_dbus_wdata),
    .bmu_iahbl_dbus_write(bmu_iahbl_dbus_write),
    .bmu_lsu_acc_err(bmu_lsu_acc_err),
    .bmu_lsu_bstack_chk_fail(bmu_lsu_bstack_chk_fail),
    .bmu_lsu_data(bmu_lsu_data),
    .bmu_lsu_data_vld(bmu_lsu_data_vld),
    .bmu_lsu_grnt(bmu_lsu_grnt),
    .bmu_lsu_trans_cmplt(bmu_lsu_trans_cmplt),
    .bmu_tcipif_dbus_acc_deny(bmu_tcipif_dbus_acc_deny),
    .bmu_tcipif_dbus_addr(bmu_tcipif_dbus_addr),
    .bmu_tcipif_dbus_chk_fail(bmu_tcipif_dbus_chk_fail),
    .bmu_tcipif_dbus_req(bmu_tcipif_dbus_req),
    .bmu_tcipif_dbus_size(bmu_tcipif_dbus_size),
    .bmu_tcipif_dbus_supv_mode(bmu_tcipif_dbus_supv_mode),
    .bmu_tcipif_dbus_wdata(bmu_tcipif_dbus_wdata),
    .bmu_tcipif_dbus_write(bmu_tcipif_dbus_write),
    .cp0_yy_machine_mode_aft_dbg(cp0_yy_machine_mode_aft_dbg),
    .cpurst_b(cpurst_b),
    .dbus_deny_clk_en(dbus_deny_clk_en),
    .deny_clk(deny_clk),
    .iahbl_bmu_dbus_acc_err(iahbl_bmu_dbus_acc_err),
    .iahbl_bmu_dbus_data(iahbl_bmu_dbus_data),
    .iahbl_bmu_dbus_data_vld(iahbl_bmu_dbus_data_vld),
    .iahbl_bmu_dbus_grnt(iahbl_bmu_dbus_grnt),
    .iahbl_bmu_dbus_trans_cmplt(iahbl_bmu_dbus_trans_cmplt),
    .lsu_bmu_addr(lsu_bmu_addr),
    .lsu_bmu_addr_check_fail(lsu_bmu_addr_check_fail),
    .lsu_bmu_idle(lsu_bmu_idle),
    .lsu_bmu_prot(lsu_bmu_prot),
    .lsu_bmu_req(lsu_bmu_req),
    .lsu_bmu_req_without_cmplt(lsu_bmu_req_without_cmplt),
    .lsu_bmu_sg_chk_fail(lsu_bmu_sg_chk_fail),
    .lsu_bmu_size(lsu_bmu_size),
    .lsu_bmu_store_error(lsu_bmu_store_error),
    .lsu_bmu_wdata(lsu_bmu_wdata),
    .lsu_bmu_wfd1(lsu_bmu_wfd1),
    .lsu_bmu_write(lsu_bmu_write),
    .pad_bmu_iahbl_base(pad_bmu_iahbl_base),
    .pad_bmu_iahbl_mask(pad_bmu_iahbl_mask),
    .pmp_bmu_dbus_acc_deny(pmp_bmu_dbus_acc_deny),
    .tcipif_bmu_dbus_acc_err(tcipif_bmu_dbus_acc_err),
    .tcipif_bmu_dbus_data(tcipif_bmu_dbus_data),
    .tcipif_bmu_dbus_data_vld(tcipif_bmu_dbus_data_vld),
    .tcipif_bmu_dbus_grnt(tcipif_bmu_dbus_grnt),
    .tcipif_bmu_dbus_trans_cmplt(tcipif_bmu_dbus_trans_cmplt)
  );

  initial begin
   deny_clk = 1'b0;
   forever #5 deny_clk = ~deny_clk;
  end
  
  task test_reset;
   begin
    $display("Test 1 : Verifying BMU FSM and Register Reset");
    cpurst_b = 1'b0;
    @(posedge deny_clk);
    $display("cross_cur_st[2:0] = %0d", dut.cross_cur_st);
    $display("iahbl_norm_hit_ff = %0d", dut.iahbl_norm_hit_ff);
    $display("cur_state = %0d", dut.cur_state);
    cpurst_b = 1'b1;
    @(negedge deny_clk);
   end
  endtask
  
  task test_bmu_biu_dbus_acc_deny;
   begin
    $display("Test 2 : BMU BIU DBUS Access Deny Logic Verification");
    pmp_bmu_dbus_acc_deny = 1'b1;
    lsu_bmu_sg_chk_fail  = 1'b0;
    lsu_bmu_store_error  = 1'b0;
    @(posedge deny_clk);
    $display("acc_deny = %0b", dut.acc_deny);
    $display("bmu_biu_dbus_acc_deny = %0b", bmu_biu_dbus_acc_deny);
    @(posedge deny_clk);
    pmp_bmu_dbus_acc_deny = 1'b0;
    lsu_bmu_sg_chk_fail  = 1'b1;
    lsu_bmu_store_error  = 1'b0;
    $display("acc_deny = %0b", dut.acc_deny);
    $display("bmu_biu_dbus_acc_deny = %0b", bmu_biu_dbus_acc_deny);
    @(posedge deny_clk);
    pmp_bmu_dbus_acc_deny = 1'b0;
    lsu_bmu_sg_chk_fail  = 1'b0;
    lsu_bmu_store_error  = 1'b1;
    $display("acc_deny = %0b", dut.acc_deny);
    $display("bmu_biu_dbus_acc_deny = %0b", bmu_biu_dbus_acc_deny);
    @(negedge deny_clk);
    pmp_bmu_dbus_acc_deny = 1'b0;
    lsu_bmu_sg_chk_fail  = 1'b0;
    lsu_bmu_store_error  = 1'b0;
   end
  endtask
  
  task test_bmu_biu_dbus_req;
   begin
    $display("Test 3 : BMU System Bus (BIU) Request Routing Logic");
    lsu_bmu_req = 1'b1;
    pad_bmu_iahbl_mask = 12'hFFF;
    pad_bmu_iahbl_base = 12'h123;
    lsu_bmu_addr = 32'h0;
    lsu_bmu_prot = 4'b1011;
    @(posedge deny_clk);
    $display("iahbl_hit = %0b", dut.iahbl_hit);
    $display("iahbl_lrw_hit_ff = %0b", dut.iahbl_lrw_hit_ff);
    $display("iahbl_hit_ff = %0b", dut.iahbl_hit_ff);
    $display("tcipif_hit = %0b", dut.tcipif_hit);
    $display("sahbl_vld = %0b", dut.sahbl_vld);
    $display("bmu_biu_dbus_req = %0b", bmu_biu_dbus_req);
    @(negedge deny_clk);
    lsu_bmu_req = 1'b0;
    pad_bmu_iahbl_mask = 12'h0;
    pad_bmu_iahbl_base = 12'h0;
    lsu_bmu_prot = 4'h0;
   end
  endtask
  
  task test_bmu_lsu_data_vld;
   begin
    $display("Test 4 : BMU LSU Data Valid Signal from IAHBL Path");
    iahbl_bmu_dbus_data_vld = 1'b1;
    tcipif_bmu_dbus_data_vld = 1'b0;
    biu_bmu_dbus_data_vld = 1'b0;
    @(posedge deny_clk);
    $display("bmu_lsu_data_vld = %0b",bmu_lsu_data_vld);
    @(negedge deny_clk);
    iahbl_bmu_dbus_data_vld = 1'b0;
   end
  endtask
  
  task test_bmu_lsu_bstack_chk_fail;
   begin
    $display("Test 5 : BMU LSU Stack/Bounds Check Failure Handling");
    iahbl_bmu_dbus_grnt = 1'b1;
    lsu_bmu_addr_check_fail = 1'b1;
    lsu_bmu_wfd1 = 1'b1;
    @(posedge deny_clk);
    @(posedge deny_clk);
    $display("dbus_grnt = %0b",dut.dbus_grnt);
    $display("cur_state = %0b", dut.cur_state);
    $display("bstck_chk_fail = %0b", dut.bstck_chk_fail);
    $display("bmu_lsu_bstack_chk_fail = %0b", bmu_lsu_bstack_chk_fail);
    @(negedge deny_clk);
    iahbl_bmu_dbus_grnt = 1'b0;
    lsu_bmu_addr_check_fail = 1'b0;
    lsu_bmu_wfd1 = 1'b0;
   end
  endtask 
  
  task test_bmu_lsu_acc_err;
   begin
    $display("Test 6 : BMU LSU Access Error on Deny Handling");
    iahbl_bmu_dbus_grnt = 1'b1;
    pmp_bmu_dbus_acc_deny = 1'b1;
    lsu_bmu_sg_chk_fail = 1'b0;
    lsu_bmu_store_error = 1'b0;
    lsu_bmu_wfd1 = 1'b1;
    @(posedge deny_clk);
    @(posedge deny_clk);
    $display("dbus_grnt = %0b",dut.dbus_grnt);
    $display("cur_state = %0d", dut.cur_state);
    $display("acc_err_for_deny = %0b", dut.acc_err_for_deny);
    $display("bmu_lsu_acc_err = %0b",bmu_lsu_acc_err);
    @(negedge deny_clk);
    iahbl_bmu_dbus_grnt = 1'b0;
    pmp_bmu_dbus_acc_deny = 1'b0;
    lsu_bmu_wfd1 = 1'b0;
   end
  endtask
  
  initial begin
   test_reset;
   test_bmu_biu_dbus_acc_deny;
   test_bmu_biu_dbus_req;
   test_bmu_lsu_data_vld;
   test_bmu_lsu_bstack_chk_fail;
   test_bmu_lsu_acc_err;
   $finish;
  end

endmodule 
