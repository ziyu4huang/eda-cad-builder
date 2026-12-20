`timescale 1ns/1ps
module tb; reg clk,rst,sig_in; wire rising,falling;
edge_detector dut(.clk(clk),.rst(rst),.sig_in(sig_in),.rising(rising),.falling(falling));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; sig_in=0; @(posedge clk);#1;@(posedge clk);#1; rst=0;
sig_in=1; #1; if(!rising) fail=fail+1;
@(posedge clk);#1; sig_in=0; #1; if(!falling) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
