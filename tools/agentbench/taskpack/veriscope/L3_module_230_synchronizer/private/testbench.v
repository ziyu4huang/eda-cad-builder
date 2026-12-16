`timescale 1ns/1ps
module tb; reg clk,rst,async_in; wire sync_out;
synchronizer dut(.clk(clk),.rst(rst),.async_in(async_in),.sync_out(sync_out));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; async_in=0; @(posedge clk);#1;@(posedge clk);#1; rst=0;
async_in=1; @(posedge clk);#1;@(posedge clk);#1; if(sync_out!==1) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
