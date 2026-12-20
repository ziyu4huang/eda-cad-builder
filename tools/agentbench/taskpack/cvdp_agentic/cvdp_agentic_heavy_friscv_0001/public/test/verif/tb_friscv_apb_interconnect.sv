`timescale 1 ns / 1 ps
module tb_friscv_apb_interconnect;

parameter ADDRW     = 16;
parameter XLEN      = 32;
parameter SLV0_ADDR = 0;
parameter SLV0_SIZE = 8;
parameter SLV1_ADDR = 8;
parameter SLV1_SIZE = 4;
parameter SLV2_ADDR = 8;
parameter SLV2_SIZE = 8;

localparam SLV0_RANGE = SLV0_ADDR + SLV0_SIZE;
localparam SLV1_RANGE = SLV1_ADDR + SLV1_SIZE;
localparam SLV2_RANGE = SLV2_ADDR + SLV2_SIZE;

logic                               aclk; 
logic                               aresetn; 
logic                               srst;
// APB Master
logic                               slv_en;
logic                               slv_wr;
logic  [ADDRW           -1:0]       slv_addr;
logic  [XLEN            -1:0]       slv_wdata;
logic  [XLEN/8          -1:0]       slv_strb;
logic  [XLEN            -1:0]       slv_rdata;
logic                               slv_ready;
// APB Slave 0
logic                               mst0_en;
logic                               mst0_wr;
logic  [ADDRW           -1:0]       mst0_addr;
logic  [XLEN            -1:0]       mst0_wdata;
logic  [XLEN/8          -1:0]       mst0_strb;
logic  [XLEN            -1:0]       mst0_rdata;
logic                               mst0_ready;
// APB Slave 1
logic                               mst1_en;
logic                               mst1_wr;
logic  [ADDRW           -1:0]       mst1_addr;
logic  [XLEN            -1:0]       mst1_wdata;
logic  [XLEN/8          -1:0]       mst1_strb;
logic  [XLEN            -1:0]       mst1_rdata;
logic                               mst1_ready;
// APB Slave 2
logic                               mst2_en;
logic                               mst2_wr;
logic  [ADDRW           -1:0]       mst2_addr;
logic  [XLEN            -1:0]       mst2_wdata;
logic  [XLEN/8          -1:0]       mst2_strb;
logic  [XLEN            -1:0]       mst2_rdata;
logic                               mst2_ready;

friscv_apb_interconnect uut (
       .aclk(aclk), 
       .aresetn(aresetn), 
       .srst(srst),
       .slv_en(slv_en),
       .slv_wr(slv_wr),
       .slv_addr(slv_addr),
       .slv_wdata(slv_wdata),
       .slv_strb(slv_strb),
       .slv_rdata(slv_rdata),
       .slv_ready(slv_ready),
       .mst0_en(mst0_en),
       .mst0_wr(mst0_wr),
       .mst0_addr(mst0_addr),
       .mst0_wdata(mst0_wdata),
       .mst0_strb(mst0_strb),
       .mst0_rdata(mst0_rdata),
       .mst0_ready(mst0_ready),
       .mst1_en(mst1_en),
       .mst1_wr(mst1_wr),
       .mst1_addr(mst1_addr),
       .mst1_wdata(mst1_wdata),
       .mst1_strb(mst1_strb),
       .mst1_rdata(mst1_rdata),
       .mst1_ready(mst1_ready),
       .mst2_en(mst2_en),
       .mst2_wr(mst2_wr),
       .mst2_addr(mst2_addr),
       .mst2_wdata(mst2_wdata),
       .mst2_strb(mst2_strb),
       .mst2_rdata(mst2_rdata),
       .mst2_ready(mst2_ready)
   );
   
   initial begin
      aclk = 0;
      forever #5 aclk = ~aclk;
   end
   
   task test_asynchronous_reset;
    begin
      $display("Test 1 : Asynchronous Rest Test");
      aresetn = 0;
      @(posedge aclk);
      aresetn = 1;
      $display("slv_rdata = %0d", slv_rdata);
      $display("slv_ready = %0d", slv_ready);
      $display("mst0_en = %0d", mst0_en);
      $display("mst0_wr = %0d", mst0_wr);
      $display("mst0_addr = %0d", mst0_addr);
      $display("mst0_wdata = %0d", mst0_wdata);
      $display("mst0_strb = %0d", mst0_strb);
      $display("mst1_en = %0d", mst1_en);
      $display("mst1_wr = %0d", mst1_wr);
      $display("mst1_addr = %0d",mst1_addr);
      $display("mst1_wdata = %0d",mst1_wdata);
      $display("mst1_strb = %0d", mst1_strb);
      $display("mst2_en = %0d", mst2_en);
      $display("mst2_wr = %0d", mst2_wr);
      $display("mst2_addr = %0d",mst2_addr);
      $display("mst2_wdata = %0d",mst2_wdata);
      $display("mst2_strb = %0d", mst2_strb);
      @(negedge aclk);
    end
   endtask
 
   
   task test_slv0_ready;
    begin
     $display("Test 2 : Slave 0 Write Handshake and Ready Signal Protocol Test");
     slv_en = 1;
     slv_wr = 1;
     slv_addr = 16'h7;
     mst0_ready = 0;
     slv_wdata = 32'h8764_9876;
     mst0_rdata = 32'h0000_00AB;
     slv_strb = 1;
     @(posedge aclk);
     @(posedge aclk);
     $display("slv0_addr = %0d",SLV0_ADDR);
     $display("slv_addr = %0d",slv_addr);
     $display("mst0_addr = %0h",mst0_addr);
     $display("mst0_en = %0b", mst0_en);
     $display("mst0_wr = %0b", mst0_wr);
     $display("mst0_wdata = %0h",mst0_wdata);
     $display("mst0_strb = %0b",mst0_strb);
     $display("slv_rdata = %0h",slv_rdata);
     $display("slv_ready = %0b",slv_ready);
     mst0_ready = 1;
     @(posedge aclk);
     $display("slv_ready = %0b",slv_ready);
     $display("mst0_en = %0b", mst0_en);
     $display("mst0_wr = %0b", mst0_wr);
     @(negedge aclk);
     slv_en = 0;
     slv_wr = 0;
     slv_addr = 16'h0;
     mst0_ready = 0;
     slv_wdata = 32'h0;
     mst0_rdata = 32'h0;
     slv_strb = 0;
     mst0_ready = 0;
    end
   endtask

   task test_slv1_ready;
    begin
     $display("Test 3 : Slave 1 Write Handshake and Ready Signal Protocol Test");
     slv_en = 1;
     slv_wr = 1;
     slv_addr = 16'hB;
     mst1_ready = 0;
     slv_wdata = 32'h4532_ABCD;
     mst1_rdata = 32'h0000_CD09;
     slv_strb = 1;
     @(posedge aclk);
     @(posedge aclk);
     $display("slv1_addr = %0d",SLV1_ADDR);
     $display("slv_addr = %0d",slv_addr);
     $display("mst1_addr = %0h",mst1_addr);
     $display("mst1_en = %0b", mst1_en);
     $display("mst1_wr = %0b", mst1_wr);
     $display("mst1_wdata = %0h",mst1_wdata);
     $display("mst1_strb = %0b",mst1_strb);
     $display("slv_rdata = %0h",slv_rdata);
     $display("slv_ready = %0b",slv_ready);
     mst1_ready = 1;
     @(posedge aclk);
     $display("slv_ready = %0b",slv_ready);
     $display("mst1_en = %0b", mst1_en);
     $display("mst1_wr = %0b", mst1_wr);
     @(negedge aclk);
     slv_en = 0;
     slv_wr = 0;
     slv_addr = 16'h0;
     mst1_ready = 0;
     slv_wdata = 32'h0;
     mst1_rdata = 32'h0;
     slv_strb = 0;
    end
   endtask
   
   task test_slv2_ready;
    begin
     $display("Test 4 : Slave 2 Write Handshake and Ready Signal Protocol Test");
     slv_en = 1;
     slv_wr = 1;
     slv_addr = 16'hC;
     mst2_ready = 0;
     slv_wdata = 32'h9895_EFDC;
     mst2_rdata = 32'h6543_2100;
     slv_strb = 1;
     @(posedge aclk);
     @(posedge aclk);
     $display("slv2_addr = %0d",SLV2_ADDR);
     $display("slv_addr = %0d",slv_addr);
     $display("mst2_addr = %0h",mst2_addr);
     $display("mst2_en = %0b", mst2_en);
     $display("mst2_wr = %0b", mst2_wr);
     $display("mst2_wdata = %0h",mst2_wdata);
     $display("mst2_strb = %0b",mst2_strb);
     $display("slv_rdata = %0h",slv_rdata);
     $display("slv_ready = %0b",slv_ready);
     mst2_ready = 1;
     @(posedge aclk);
     $display("slv_ready = %0b",slv_ready);
     $display("mst2_en = %0b", mst2_en);
     $display("mst2_wr = %0b", mst2_wr);
     @(negedge aclk);
     slv_en = 0;
     slv_wr = 0;
     slv_addr = 16'h0;
     mst2_ready = 0;
     slv_wdata = 32'h0;
     mst2_rdata = 32'h0;
     slv_strb = 0;
    end
   endtask
   
   task test_unmapped_address_default_ready;
    begin
     $display("Test 5 : Out-of-Range Address Handling Test");
     slv_en = 1;
     slv_wr = 1;
     slv_addr = 16'h12;
     @(posedge aclk);
     @(posedge aclk);
     $display("slv_ready = %0b",slv_ready);
     @(negedge aclk);
     slv_en = 0;
     slv_wr = 0;
     slv_addr = 16'h0;
    end
   endtask 
   
   task test_idle_state_default_outputs;
    begin
     $display("Test 6 : Idle State and Default Output Verification");
     slv_en = 0;
     @(posedge aclk);
     @(posedge aclk);
     $display("slv_rdata = %0d", slv_rdata);
      $display("slv_ready = %0d", slv_ready);
      $display("mst0_en = %0d", mst0_en);
      $display("mst0_wr = %0d", mst0_wr);
      $display("mst0_addr = %0d", mst0_addr);
      $display("mst0_wdata = %0d", mst0_wdata);
      $display("mst0_strb = %0d", mst0_strb);
      $display("mst1_en = %0d", mst1_en);
      $display("mst1_wr = %0d", mst1_wr);
      $display("mst1_addr = %0d",mst1_addr);
      $display("mst1_wdata = %0d",mst1_wdata);
      $display("mst1_strb = %0d", mst1_strb);
      $display("mst2_en = %0d", mst2_en);
      $display("mst2_wr = %0d", mst2_wr);
      $display("mst2_addr = %0d",mst2_addr);
      $display("mst2_wdata = %0d",mst2_wdata);
      $display("mst2_strb = %0d", mst2_strb);
      @(negedge aclk);
    end
   endtask
   
   task test_synchronous_reset;
    begin
      $display("Test 7 : Synchronous Rest Test");
      srst = 1;
      @(posedge aclk);
      srst = 0;
      $display("slv_rdata = %0d", slv_rdata);
      $display("slv_ready = %0d", slv_ready);
      $display("mst0_en = %0d", mst0_en);
      $display("mst0_wr = %0d", mst0_wr);
      $display("mst0_addr = %0d", mst0_addr);
      $display("mst0_wdata = %0d", mst0_wdata);
      $display("mst0_strb = %0d", mst0_strb);
      $display("mst1_en = %0d", mst1_en);
      $display("mst1_wr = %0d", mst1_wr);
      $display("mst1_addr = %0d",mst1_addr);
      $display("mst1_wdata = %0d",mst1_wdata);
      $display("mst1_strb = %0d", mst1_strb);
      $display("mst2_en = %0d", mst2_en);
      $display("mst2_wr = %0d", mst2_wr);
      $display("mst2_addr = %0d",mst2_addr);
      $display("mst2_wdata = %0d",mst2_wdata);
      $display("mst2_strb = %0d", mst2_strb);
      @(negedge aclk);
    end
   endtask
    
      
   
   initial begin
     test_asynchronous_reset;
     test_slv0_ready;
     test_slv1_ready;
     test_slv2_ready;
     test_unmapped_address_default_ready;
     test_idle_state_default_outputs;
     test_synchronous_reset;
     $finish;
   end
 endmodule
   
