`timescale 1ns/1ps

module tb_cr_clint_regs;

  // Inputs
  reg           busif_regs_msip_sel;
  reg           busif_regs_mtimecmp_hi_sel;
  reg           busif_regs_mtimecmp_lo_sel;
  reg    [31:0] busif_regs_wdata;
  reg           busif_regs_write_vld;
  reg           clint_clk;
  reg    [1 :0] cpu_clint_mode;
  reg           cpurst_b;
  reg           sysio_clint_me_int;
  reg    [63:0] sysio_clint_mtime;

  // Outputs
  wire          clint_cpu_me_int;
  wire          clint_cpu_ms_int;
  wire          clint_cpu_mt_int;
  wire   [31:0] msip_value;
  wire   [31:0] mtime_hi_value;
  wire   [31:0] mtime_lo_value;
  wire   [31:0] mtimecmp_hi_value;
  wire   [31:0] mtimecmp_lo_value;

  // Instantiate DUT
  cr_clint_regs dut(
    .busif_regs_msip_sel         (busif_regs_msip_sel),
    .busif_regs_mtimecmp_hi_sel  (busif_regs_mtimecmp_hi_sel),
    .busif_regs_mtimecmp_lo_sel  (busif_regs_mtimecmp_lo_sel),
    .busif_regs_wdata            (busif_regs_wdata),
    .busif_regs_write_vld        (busif_regs_write_vld),
    .clint_clk                   (clint_clk),
    .clint_cpu_me_int            (clint_cpu_me_int),
    .clint_cpu_ms_int            (clint_cpu_ms_int),
    .clint_cpu_mt_int            (clint_cpu_mt_int),
    .cpu_clint_mode              (cpu_clint_mode),
    .cpurst_b                    (cpurst_b),
    .msip_value                  (msip_value),
    .mtime_hi_value              (mtime_hi_value),
    .mtime_lo_value              (mtime_lo_value),
    .mtimecmp_hi_value           (mtimecmp_hi_value),
    .mtimecmp_lo_value           (mtimecmp_lo_value),
    .sysio_clint_me_int          (sysio_clint_me_int),
    .sysio_clint_mtime           (sysio_clint_mtime)
  );

  // Clock generation
  initial clint_clk = 0;
  always #5 clint_clk = ~clint_clk;

  // Task: Reset
  task test_reset_dut;
    begin
      cpurst_b = 0;
      busif_regs_msip_sel = 0;
      busif_regs_mtimecmp_hi_sel = 0;
      busif_regs_mtimecmp_lo_sel = 0;
      busif_regs_wdata = 0;
      busif_regs_write_vld = 0;
      cpu_clint_mode = 2'b00;
      sysio_clint_me_int = 0;
      sysio_clint_mtime = 64'b0;
      repeat(3) @(posedge clint_clk);
      cpurst_b = 1;
      repeat(2) @(posedge clint_clk); // Give time for reset to release
      $display("Test1: msip_value = %h, mtimecmp_hi_value = %h, mtimecmp_lo_value = %h, clint_cpu_me_int = %b", msip_value, mtimecmp_hi_value, mtimecmp_lo_value, clint_cpu_me_int);
    end
  endtask

  // Task: Write MSIP in M-mode
  task test_write_msip_mmode;
    begin
      cpu_clint_mode = 2'b11; // M-mode
      busif_regs_wdata = 32'h1;
      busif_regs_msip_sel = 1;
      busif_regs_write_vld = 1;
      @(posedge clint_clk); // Hold for at least 2 clock
      @(posedge clint_clk);
      $display("Test2: Write MSIP in M-mode msip_value = %h, clint_cpu_ms_int = %b", msip_value, clint_cpu_ms_int);
    end
  endtask

  // Task: Write MTIMECMP_LO in M-mode
  task test_write_mtimecmp_lo_mmode;
    begin
      cpu_clint_mode = 2'b11;
      busif_regs_wdata = 32'hA5A5A5A5;
      busif_regs_mtimecmp_lo_sel = 1;
      busif_regs_write_vld = 1;
      @(posedge clint_clk);
      @(posedge clint_clk);
      $display("Test3: Write MTIMECMP_LO in M-mode mtimecmp_lo_value = %h", mtimecmp_lo_value);
    end
  endtask

  // Task: Write MTIMECMP_HI in M-mode
  task test_write_mtimecmp_hi_mmode;
    begin
      cpu_clint_mode = 2'b11;
      busif_regs_wdata = 32'h5A5A5A5A;
      busif_regs_mtimecmp_hi_sel = 1;
      busif_regs_write_vld = 1;
      @(posedge clint_clk);
      @(posedge clint_clk);
      $display("Test4: Write MTIMECMP_HI in M-mode mtimecmp_hi_value = %h", mtimecmp_hi_value);
    end
  endtask

  // Task: Write MSIP in non M-mode
  task test_write_msip_non_mmode;
    begin
      cpurst_b = 0;
      @(posedge clint_clk);
      cpurst_b = 1;
      cpu_clint_mode = 2'b01; // Not M-mode
      busif_regs_wdata = 32'h1;
      busif_regs_msip_sel = 1;
      busif_regs_write_vld = 1;
      $display("Test5: Write MSIP in non M-mode msip_value = %h, clint_cpu_ms_int = %b", msip_value, clint_cpu_ms_int);
    end
  endtask

  // Task: Write MTIMECMP_LO in non M-mode
  task test_write_mtimecmp_lo_non_mmode;
    begin
      cpurst_b = 0;
      @(posedge clint_clk);
      cpurst_b = 1;
      cpu_clint_mode = 2'b00;
      busif_regs_wdata = 32'h12345678;
      busif_regs_mtimecmp_lo_sel = 1;
      busif_regs_write_vld = 1;
      @(posedge clint_clk);
      @(posedge clint_clk);
      $display("Test6: Write MTIMECMP_LO in non M-mode mtimecmp_lo_value = %h", mtimecmp_lo_value);
    end
  endtask

  // Task: MTIME update
  task test_mtime_update;
    begin
      sysio_clint_mtime = 64'hFFFF0000AAAA5555;
      @(posedge clint_clk);
      $display("Test7: mtime_lo_value = %h, mtime_hi_value = %h", mtime_lo_value, mtime_hi_value);
    end
  endtask

  // Task: MT interrupt generation
  task test_mtint_trigger;
   begin
    // Set up mtimecmp_lo = 0x10
    cpu_clint_mode = 2'b11;
    // Write to mtimecmp_lo
    busif_regs_wdata = 32'h00000010;
    busif_regs_mtimecmp_lo_sel = 1;
    busif_regs_write_vld = 1;
    @(posedge clint_clk);
    @(posedge clint_clk);
    busif_regs_mtimecmp_lo_sel = 0;
    // Write to mtimecmp_hi
    busif_regs_wdata = 32'h00000000;
    busif_regs_mtimecmp_hi_sel = 1;
    busif_regs_write_vld = 1;
    @(posedge clint_clk);
    @(posedge clint_clk);
    busif_regs_mtimecmp_hi_sel = 0;
    // mtime less than mtimecmp
    sysio_clint_mtime = 64'h000000000000000F;
    @(posedge clint_clk);
    $display("Test8: Before crossing mtimecmp clint_cpu_mt_int = %b", clint_cpu_mt_int);

    // mtime greater than mtimecmp
    sysio_clint_mtime = 64'h0000000000000011;
    @(posedge clint_clk);
    $display("Test8: After crossing mtimecmp clint_cpu_mt_int = %b", clint_cpu_mt_int);
   end
  endtask


  // Task: ME external interrupt pass through
  task test_me_int_passthru;
    begin
      sysio_clint_me_int = 1;
      @(posedge clint_clk);
      $display("Test9: clint_cpu_me_int = %b", clint_cpu_me_int);
      sysio_clint_me_int = 0;
      @(posedge clint_clk);
      $display("Test9: clint_cpu_me_int = %b", clint_cpu_me_int);
    end
  endtask

  // Task: MSIP clear
  task test_msip_clear;
    begin
      cpu_clint_mode = 2'b11;
      busif_regs_wdata = 32'h0;
      busif_regs_msip_sel = 1;
      busif_regs_write_vld = 1;
      @(posedge clint_clk);
      @(posedge clint_clk);
      $display("Test10: Clear MSIP msip_value = %h, clint_cpu_ms_int = %b", msip_value, clint_cpu_ms_int);
    end
  endtask

  
  // Test sequence
  initial begin
    test_reset_dut;
    test_write_msip_mmode;
    test_write_mtimecmp_lo_mmode;
    test_write_mtimecmp_hi_mmode;
    test_write_msip_non_mmode;
    test_write_mtimecmp_lo_non_mmode;
    test_mtime_update;
    test_mtint_trigger;
    test_me_int_passthru;
    test_msip_clear;
    
    $display("All testcases completed");
    $finish;
  end

endmodule
