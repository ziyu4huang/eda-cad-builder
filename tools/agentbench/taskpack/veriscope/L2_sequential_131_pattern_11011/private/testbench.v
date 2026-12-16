`timescale 1ns/1ps
module tb; reg clk,rst,in; wire found;
pattern_11011 dut(.clk(clk),.rst(rst),.in(in),.found(found));
initial clk=0; always #5 clk=~clk;
integer fail;
task sb; input b; begin in=b; @(posedge clk);#1; end endtask
initial begin fail=0; rst=1; in=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
sb(1);sb(1);sb(0);sb(1);sb(1); if(!found) fail=fail+1;
sb(0); if(found) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
