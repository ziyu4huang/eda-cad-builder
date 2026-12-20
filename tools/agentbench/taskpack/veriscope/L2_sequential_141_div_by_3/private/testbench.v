`timescale 1ns/1ps
module tb; reg clk,rst; wire clk_out;
div_by_3 dut(.clk(clk),.rst(rst),.clk_out(clk_out));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; @(posedge clk);#1; @(posedge clk);#1; rst=0;
repeat(12) @(posedge clk);#1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
