`timescale 1ns/1ps
module tb; reg clk,rst,wr_en,rd_en; reg [15:0] din; wire [15:0] dout; wire full,empty;
fifo_16x16 dut(.clk(clk),.rst(rst),.wr_en(wr_en),.rd_en(rd_en),.din(din),.dout(dout),.full(full),.empty(empty));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; wr_en=0; rd_en=0; din=0;
@(posedge clk);#1; @(posedge clk);#1; rst=0;
if(!empty) fail=fail+1;
din=16'h1234; wr_en=1; @(posedge clk);#1; wr_en=0;
if(empty) fail=fail+1;
rd_en=1; @(posedge clk);#1; rd_en=0;
if(dout!==16'h1234) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
