`timescale 1ns/1ps
`define DATA_TYPE__LEN 3

module tb_DCache_Arbiter;

  // Clock and reset
  reg clk;
  reg rst;

  // DCache Read Port Signals
  reg                  DCache_RdReq_Valid;
  reg      [55:0]      DCache_RdReq_Paddr;
  reg      [`DATA_TYPE__LEN-1:0] DCache_RdReq_DataType;
  reg                  DCache_RdReq_Abort;
  wire                 DCache_RdResp_Done;
  wire                 DCache_RdResp_Ready;
  wire     [63:0]      DCache_RdResp_Data;

  // DCache Write Port Signals
  reg                  DCache_WrReq_Valid;
  reg      [`DATA_TYPE__LEN-1:0] DCache_WrReq_DataType;
  reg      [55:0]      DCache_WrReq_Paddr;
  reg      [63:0]      DCache_WrReq_Data;
  wire                 DCache_WrResp_Done;
  wire                 DCache_WrResp_Ready;

  // Arbiter Ports Signals
  wire                 DCache_Req_Valid;
  wire                 DCache_Req_Type;
  wire     [`DATA_TYPE__LEN-1:0] DCache_Req_DataType;
  wire     [55:0]      DCache_Req_Paddr;
  wire     [63:0]      DCache_Req_Wrdata;
  wire                 DCache_Req_Rdabort;
  reg                  DCache_Resp_Done;
  reg                  DCache_Resp_Ready;
  reg      [63:0]      DCache_Resp_Rddata;

  // Instantiate the DUT
  DCache_Arbiter #(
    .PORTS(2)
  ) dut (
    .clk                   (clk),
    .rst                   (rst),
    .DCache_RdReq_Valid    (DCache_RdReq_Valid),
    .DCache_RdReq_Paddr    (DCache_RdReq_Paddr),
    .DCache_RdReq_DataType (DCache_RdReq_DataType),
    .DCache_RdReq_Abort    (DCache_RdReq_Abort),
    .DCache_RdResp_Done    (DCache_RdResp_Done),
    .DCache_RdResp_Ready   (DCache_RdResp_Ready),
    .DCache_RdResp_Data    (DCache_RdResp_Data),
    .DCache_WrReq_Valid    (DCache_WrReq_Valid),
    .DCache_WrReq_DataType (DCache_WrReq_DataType),
    .DCache_WrReq_Paddr    (DCache_WrReq_Paddr),
    .DCache_WrReq_Data     (DCache_WrReq_Data),
    .DCache_WrResp_Done    (DCache_WrResp_Done),
    .DCache_WrResp_Ready   (DCache_WrResp_Ready),
    .DCache_Req_Valid      (DCache_Req_Valid),
    .DCache_Req_Type       (DCache_Req_Type),
    .DCache_Req_DataType   (DCache_Req_DataType),
    .DCache_Req_Paddr      (DCache_Req_Paddr),
    .DCache_Req_Wrdata     (DCache_Req_Wrdata),
    .DCache_Req_Rdabort    (DCache_Req_Rdabort),
    .DCache_Resp_Done      (DCache_Resp_Done),
    .DCache_Resp_Ready     (DCache_Resp_Ready),
    .DCache_Resp_Rddata    (DCache_Resp_Rddata)
  );

  // Clock generation: 100 MHz
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  //--------------------------------------------------------------------------------
  // initial block: deassert reset, then call four mini-tests in sequence
  //--------------------------------------------------------------------------------
  initial begin
    // 1) Apply reset
    rst                   = 1;
    DCache_RdReq_Valid    = 0;
    DCache_RdReq_Paddr    = 56'h0;
    DCache_RdReq_DataType = 3'b000;
    DCache_RdReq_Abort    = 0;
    DCache_WrReq_Valid    = 0;
    DCache_WrReq_DataType = 3'b000;
    DCache_WrReq_Paddr    = 56'h0;
    DCache_WrReq_Data     = 64'h0;
    DCache_Resp_Done      = 0;
    DCache_Resp_Ready     = 0;
    DCache_Resp_Rddata    = 64'h0;

    #20;
    @(posedge clk);
    rst = 0;

    // Give the DUT two full clocks to come out of reset and clear any stray pending bits.
    @(posedge clk);
    @(posedge clk);

    // Now call each self-contained task:
    test_immediate_write_after_reset;
    test_immediate_read_after_reset;
    test_simultaneous_rw_after_reset;
    test_abort_read;

    #20;
    $display("All simple tasks completed");
    $finish;
  end

  //--------------------------------------------------------------------------------
  // Task 1: Single write immediately after reset
  //   - DUT is idle: arbiter_busy=0, req_pending={0,0}, last_valid=0.
  //   - Drive one write with Resp_Ready=1; sample grant next clock.
  //--------------------------------------------------------------------------------
  task test_immediate_write_after_reset;
    begin
      $display("test_immediate_write_after_reset: Start");

      // Drive the write request on the next cycle
      DCache_WrReq_Paddr    = 56'h1234_5678_9ABC;
      DCache_WrReq_DataType = 3'b101;
      DCache_WrReq_Data     = 64'hFEED_FACE_CAFE_D00D;
      DCache_WrReq_Valid    = 1;
      DCache_RdReq_Valid    = 0;
      DCache_Resp_Ready     = 1;

      // On the very next posedge, the arbiter _must_ grant that write
      @(posedge clk);
      @(posedge clk);
      $display("  Grant: Req_Valid=%b, Req_Type=%b, Req_Paddr=0x%h, Req_Wrdata=0x%h, Req_DataType=%b , arbiter_busy=%b , req_pending=%b , DCache_WrReq_Valid = %b",
               DCache_Req_Valid,
               DCache_Req_Type,        // expect 1
               DCache_Req_Paddr,       // expect 0x123456789ABC
               DCache_Req_Wrdata,      // expect 0xFEEDFACECAFED00D
               DCache_Req_DataType,    // expect 101
               dut.arbiter_busy,
               dut.req_pending,
               DCache_WrReq_Valid);   

      // One cycle later, complete the write:
      @(posedge clk);
      DCache_Resp_Done   = 1;   // (Active_Req==1 internally → clears req_pending[1])
      DCache_WrReq_Valid = 0;

      // Finally, sample the write-response one more clock later
      @(posedge clk);
      $display("  WrResp_Ready=%b, WrResp_Done=%b",
               DCache_WrResp_Ready,  // expect 1
               DCache_WrResp_Done);  // expect 1 for exactly one cycle

      $display("test_immediate_write_after_reset: End\n");
      DCache_Resp_Done   = 0;
    end
  endtask

  //--------------------------------------------------------------------------------
  // Task 2: Single read immediately after reset
  //   - Arbiter is idle once more (we just cleared the write).
  //   - Drive one read with Resp_Ready=1; sample grant next clock.
  //   - Wait one cycle for Active_Req→0, then assert Done.
  //--------------------------------------------------------------------------------
  task test_immediate_read_after_reset;
    begin
      $display("test_immediate_read_after_reset: Start");

      // First, ensure no leftover write is pending
      DCache_WrReq_Valid = 0;
      DCache_Resp_Done   = 0;
      @(posedge clk);
      @(posedge clk);

      // Drive the read request
      DCache_RdReq_Paddr    = 56'hA5A5_A5A5_A5A5;
      DCache_RdReq_DataType = 3'b010;
      DCache_RdReq_Valid    = 1;
      DCache_RdReq_Abort    = 0;
      DCache_Resp_Ready     = 1;
      DCache_Resp_Rddata    = 64'hDEAD_BEEF_CAFE_BABE;

      // On next clock: arbiter_takes the read
      @(posedge clk);
      @(posedge clk);
      $display("  Grant: Req_Valid=%b, Req_Type=%b, Req_Paddr=0x%h, Req_DataType=%b",
               DCache_Req_Valid,
               DCache_Req_Type,        // expect 0
               DCache_Req_Paddr,       // expect 0xA5A5A5A5A5A5
               DCache_Req_DataType);   // expect 010

      // Wait one more clock so that Active_Req becomes 0
      @(posedge clk);
      DCache_Resp_Done = 1;  // (Active_Req==0 & Resp_Done==1 → clears req_pending[0])

      // Next clock: clear signals
      @(posedge clk);
      DCache_Resp_Done   = 0;
      DCache_RdReq_Valid = 0;

      // One more clock to let things settle, then sample the response
      @(posedge clk);
      $display("  RdResp_Ready=%b, RdResp_Data=0x%h, RdResp_Done=%b",
               DCache_RdResp_Ready,  // expect 1
               DCache_RdResp_Data,   // expect 0xDEADBEEFCAFEBABE
               DCache_RdResp_Done);  // expect 1 for exactly one cycle

      $display("test_immediate_read_after_reset: End\n");
    end
  endtask

  //--------------------------------------------------------------------------------
  // Task 3: Simultaneous read+write immediately after reset
  //   - At reset, last_valid=0. Driving both should pick the write.
  //--------------------------------------------------------------------------------
  task test_simultaneous_rw_after_reset;
    begin
      $display("test_simultaneous_rw_after_reset: Start");

      // Ensure idle again
      DCache_RdReq_Valid    = 0;
      DCache_WrReq_Valid    = 0;
      DCache_Resp_Done      = 0;
      DCache_Resp_Ready     = 0;
      @(posedge clk);
      @(posedge clk);

      // Drive both read and write together
      DCache_RdReq_Paddr    = 56'h1111_1111_1111;
      DCache_RdReq_DataType = 3'b001;
      DCache_RdReq_Abort    = 0;
      DCache_RdReq_Valid    = 1;
      DCache_WrReq_Paddr    = 56'h2222_2222_2222;
      DCache_WrReq_DataType = 3'b011;
      DCache_WrReq_Data     = 64'hAAAA_AAAA_5555_5555;
      DCache_WrReq_Valid    = 1;
      DCache_Resp_Ready     = 1;

      // On the very next clock, last_valid=0 → write wins
      @(posedge clk);
      @(posedge clk);
      $display("  Grant: Req_Valid=%b, Req_Type=%b (expect 1 for write), Req_Paddr=0x%h",
               DCache_Req_Valid,
               DCache_Req_Type,   // expect 1
               DCache_Req_Paddr); // expect 0x2222_2222_2222

      // Complete that write
      @(posedge clk);
      DCache_Resp_Done   = 1;   // (Active_Req=1 → clears req_pending[1])
      DCache_WrReq_Valid = 0;
      DCache_RdReq_Valid = 0;

      @(posedge clk);
      DCache_Resp_Done = 0;

      // One more clock to settle
      @(posedge clk);
      $display("test_simultaneous_rw_after_reset: End\n");
    end
  endtask

  //--------------------------------------------------------------------------------
  // Task 4: Abort a read before it completes
  //   - Drive a read, wait one clock (so Active_Req→0), then assert RdReq_Abort=1.
  //   - Confirm that no read‐response ever appears.
  //--------------------------------------------------------------------------------
  task test_abort_read;
    begin
      $display("test_abort_read: Start");

      // Ensure idle
      DCache_RdReq_Valid    = 0;
      DCache_RdReq_Abort    = 0;
      DCache_Resp_Done      = 0;
      DCache_Resp_Ready     = 0;
      @(posedge clk);

      // Drive a read
      DCache_RdReq_Paddr    = 56'h3333_3333_3333;
      DCache_RdReq_DataType = 3'b010;
      DCache_RdReq_Valid    = 1;
      DCache_RdReq_Abort    = 0;
      DCache_WrReq_Valid    = 0;
      DCache_Resp_Ready     = 1;

      // Next clock: arbiter must grant the read
      @(posedge clk);
      $display("  Read accepted: Req_Paddr=0x%h", DCache_Req_Paddr);

      // Wait one clock so that Active_Req→0 inside the DUT
      @(posedge clk);

      // Now assert abort
      DCache_RdReq_Abort = 1;
      DCache_RdReq_Valid = 0;

      // One more clock so DUT sees (Active_Req==0 & RdReq_Abort==1) → clears req_pending[0]
      @(posedge clk);
      DCache_RdReq_Abort = 0;

      // Finally sample: there should be no RdResp_Done
      @(posedge clk);
      $display("  After abort: RdResp_Done=%b, RdResp_Ready=%b",
               DCache_RdResp_Done,  // expect 0
               DCache_RdResp_Ready); // expect 1 or 0 depending on Ready port

      $display("test_abort_read: End\n");
    end
  endtask

endmodule

