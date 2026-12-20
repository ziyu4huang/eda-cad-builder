`timescale 1ns/1ps

module tb_simple_arbiter;

    // Parameters
    localparam PORTS = 3;
    localparam ADDR_WIDTH = 56;   // Use smaller width for test simplicity
    localparam DATA_WIDTH = 64;
    localparam DATA_TYPE_WIDTH = 3;

    // DUT signals
    reg                                 clk, rst;
    reg                                 InReq0_Valid;
    reg         [ADDR_WIDTH-1:0]        InReq0_Addr;
    reg         [DATA_TYPE_WIDTH-1:0]   InReq0_DataType;
    reg                                 InReq0_Abort;
    wire                                InResp0_Done;
    wire                                InResp0_Ready;
    wire [DATA_WIDTH-1:0]               InResp0_Data;
    
    reg                                 InReq1_Valid;
    reg  [ADDR_WIDTH-1:0]               InReq1_Addr;
    reg  [DATA_TYPE_WIDTH-1:0]          InReq1_DataType;
    reg                                 InReq1_Abort;
    wire                                InResp1_Done;
    wire                                InResp1_Ready;
    wire [DATA_WIDTH-1:0]               InResp1_Data;
    
    reg                                 InReq2_Valid;
    reg  [ADDR_WIDTH-1:0]               InReq2_Addr;
    reg  [DATA_TYPE_WIDTH-1:0]          InReq2_DataType;
    reg                                 InReq2_Abort;
    wire                                InResp2_Done;
    wire                                InResp2_Ready;
    wire [DATA_WIDTH-1:0]               InResp2_Data;
    
    wire                                OutReq_Valid;
    wire  [ADDR_WIDTH-1:0]              OutReq_Addr;
    wire  [DATA_TYPE_WIDTH-1:0]         OutReq_DataType;
    wire                                OutReq_Abort;
    reg                                 OutResp_Done;
    reg                                 OutResp_Ready;
    reg   [DATA_WIDTH-1:0]              OutResp_Data;
    
    
    simple_arbiter dut (
     .clk(clk),
     .rst(rst),
     .InReq0_Valid(InReq0_Valid),
     .InReq0_Addr(InReq0_Addr),
     .InReq0_DataType(InReq0_DataType),
     .InReq0_Abort(InReq0_Abort),
     .InResp0_Done(InResp0_Done),
     .InResp0_Ready(InResp0_Ready),
     .InResp0_Data(InResp0_Data),
     .InReq1_Valid(InReq1_Valid),
     .InReq1_Addr(InReq1_Addr),
     .InReq1_DataType(InReq1_DataType),
     .InReq1_Abort(InReq1_Abort),
     .InResp1_Done(InResp1_Done),
     .InResp1_Ready(InResp1_Ready),
     .InResp1_Data(InResp1_Data),
     .InReq2_Valid(InReq2_Valid),
     .InReq2_Addr(InReq2_Addr),
     .InReq2_DataType(InReq2_DataType),
     .InReq2_Abort(InReq2_Abort),
     .InResp2_Done(InResp2_Done),
     .InResp2_Ready(InResp2_Ready),
     .InResp2_Data(InResp2_Data),
     .OutReq_Valid(OutReq_Valid),
     .OutReq_Addr(OutReq_Addr),
     .OutReq_DataType(OutReq_DataType),
     .OutReq_Abort(OutReq_Abort),
     .OutResp_Done(OutResp_Done),
     .OutResp_Ready(OutResp_Ready),
     .OutResp_Data(OutResp_Data)
   );
   
   initial begin
    clk = 0;
    forever #5 clk = ~clk;  // Toggle every 5ns
   end
   
   task test_InResp0_Done;
    begin
      $display("Test 1 : Verification of Response Completion Signaling for Port 0 Request");
      InReq0_Valid = 1'b1;
      InReq1_Valid = 1'b0;
      InReq2_Valid = 1'b0;
      @(posedge clk);
      @(posedge clk);
      OutResp_Ready = 1'b1;
      InReq0_Abort = 1'b0;
      @(posedge clk);
      @(posedge clk);
      OutResp_Done = 1'b1;
      @(posedge clk);
      @(posedge clk);
      $display("InResp0_Done = %d",InResp0_Done);
      $display("InResp1_Done = %d",InResp1_Done);
      $display("InResp2_Done = %d",InResp2_Done);
      @(negedge clk);
      InReq0_Valid = 1'b0;
    end
   endtask
   
   task test_InResp1_Done;
    begin
      $display("Test 2 : Verification of Response Completion Signaling for Port 1 Request");
      InReq1_Valid = 1'b1;
      @(posedge clk);
      @(posedge clk);
      OutResp_Ready = 1'b1;
      InReq1_Abort = 1'b0;
      @(posedge clk);
      @(posedge clk);
      OutResp_Done = 1;
      @(posedge clk);
      @(posedge clk);
      $display("InResp0_Done = %d",InResp0_Done);
      $display("InResp1_Done = %d",InResp1_Done);
      $display("InResp2_Done = %d",InResp2_Done);
      @(negedge clk);
      InReq1_Valid = 1'b0;
    end
   endtask
   
   task test_InResp2_Done;
    begin
      $display("Test 3 : Verification of Response Completion Signaling for Port 2 Request");
      InReq2_Valid = 1'b1;
      @(posedge clk);
      @(posedge clk);
      OutResp_Ready = 1'b1;
      InReq2_Abort = 1'b0;
      @(posedge clk);
      @(posedge clk);
      OutResp_Done = 1;
      @(posedge clk);
      @(posedge clk);
      $display("InResp0_Done = %d",InResp0_Done);
      $display("InResp1_Done = %d",InResp1_Done);
      $display("InResp2_Done = %d",InResp2_Done);
      @(negedge clk);
      InReq2_Valid = 1'b0;
    end
   endtask
   
   task test_InResp0_Data;
    begin
      $display("Test 4 : Verification of Response Data Routing for Port 0 Requests");
      InReq0_Valid = 1'b1;
      InReq1_Valid = 1'b0;
      InReq2_Valid = 1'b0;
      @(posedge clk);
      @(posedge clk);
      OutResp_Ready = 1'b1;
      InReq0_Abort = 1'b0;
      @(posedge clk);
      @(posedge clk);
      OutResp_Data = 64'h5678_4321_1234_ABCD;
      @(posedge clk);
      @(posedge clk);
      $display("InResp0_Data = %h",InResp0_Data);
      $display("InResp1_Data = %h",InResp1_Data);
      $display("InResp2_Data = %h",InResp2_Data);
      @(negedge clk);
      InReq0_Valid = 1'b0;
    end
   endtask
   
   task test_InResp1_Data;
    begin
      $display("Test 5 : Verification of Response Data Routing for Port 1 Requests");
      InReq0_Valid = 1'b0;
      InReq1_Valid = 1'b1;
      InReq2_Valid = 1'b0;
      @(posedge clk);
      @(posedge clk);
      OutResp_Ready = 1'b1;
      InReq1_Abort = 1'b0;
      @(posedge clk);
      @(posedge clk);
      OutResp_Data = 64'h1111_7986_8986_BFAD;
      @(posedge clk);
      @(posedge clk);
      $display("InResp0_Data = %h",InResp0_Data);
      $display("InResp1_Data = %h",InResp1_Data);
      $display("InResp2_Data = %h",InResp2_Data);
      @(negedge clk);
      InReq1_Valid = 1'b0;
    end
   endtask
   
   task test_InResp2_Data;
    begin
      $display("Test 6 : Verification of Response Data Routing for Port 2 Requests");
      InReq0_Valid = 1'b0;
      InReq1_Valid = 1'b0;
      InReq2_Valid = 1'b1;
      @(posedge clk);
      @(posedge clk);
      OutResp_Ready = 1'b1;
      InReq2_Abort = 1'b0;
      @(posedge clk);
      @(posedge clk);
      OutResp_Data = 64'h7986_8986_BFAD_9898;
      @(posedge clk);
      @(posedge clk);
      $display("InResp0_Data = %h",InResp0_Data);
      $display("InResp1_Data = %h",InResp1_Data);
      $display("InResp2_Data = %h",InResp2_Data);
      @(negedge clk);
      InReq2_Valid = 1'b0;
    end
   endtask
   
   task test_OutReq_Abort;
    begin
      $display("Test 7 : Verification of OutReq_Abort Signal Propagation for All Input Ports");
      InReq0_Valid = 1'b1;
      InReq1_Valid = 1'b0;
      InReq2_Valid = 1'b0;
      @(posedge clk);
      @(posedge clk);
      OutResp_Ready = 1'b1;
      InReq0_Abort = 1'b0;
      @(posedge clk);
      InReq0_Abort = 1'b1;
      @(posedge clk);
      $display("First Time OutReq_Abort = %d",OutReq_Abort);
      @(negedge clk);
      InReq0_Valid = 1'b0;
      InReq1_Valid = 1'b1;
      InReq2_Valid = 1'b0;
      @(posedge clk);
      @(posedge clk);
      OutResp_Ready = 1'b1;
      InReq1_Abort = 1'b0;
      @(posedge clk);
      @(posedge clk);
      @(posedge clk);
      InReq1_Abort = 1'b1;
      @(posedge clk);
      $display("Second Time OutReq_Abort = %d",OutReq_Abort);
      @(negedge clk);
      InReq0_Valid = 1'b0;
      InReq1_Valid = 1'b0;
      InReq2_Valid = 1'b1;
      @(posedge clk);
      @(posedge clk);
      OutResp_Ready = 1'b1;
      InReq2_Abort = 1'b0;
      @(posedge clk);
      @(posedge clk);
      @(posedge clk);
      InReq2_Abort = 1'b1;
      @(posedge clk);
      $display("Third Time OutReq_Abort = %d",OutReq_Abort);
      @(negedge clk);
      InReq2_Valid = 1'b0;
    end
  endtask
   
   
   initial begin
    rst = 1'b1;
    InReq0_Valid = 1'b0;
    InReq0_Addr  = 56'h0;
    InReq0_DataType = 3'h0;
    InReq0_Abort = 1'b0;
    InReq1_Valid = 1'b0;
    InReq1_Addr  = 56'h0;
    InReq1_DataType = 3'h0;
    InReq2_Valid = 1'b0;
    InReq2_Addr = 56'h0;
    InReq2_DataType = 3'h0;
    InReq2_Abort = 1'b0;
    OutResp_Done = 1'b0;
    OutResp_Ready = 1'b0;
    OutResp_Data = 64'h0;
    
    @(posedge clk);
    rst = 0;
    test_InResp0_Done;
    test_InResp1_Done;
    test_InResp2_Done;
    rst = 1;
    @(posedge clk);
    rst = 0;
    test_InResp0_Data;
    test_InResp1_Data;
    test_InResp2_Data;
    test_OutReq_Abort;
    $finish;
   end
endmodule
  
