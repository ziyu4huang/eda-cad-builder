`timescale 1ns/1ps
module tb; reg clk1,clk2,rst,sel; wire [7:0] count;
dual_clk_counter dut(.clk1(clk1),.clk2(clk2),.rst(rst),.sel(sel),.count(count));
initial clk1=0; always #5 clk1=~clk1;
initial clk2=0; always #7 clk2=~clk2;
integer fail;
initial begin fail=0; rst=1; sel=0; @(posedge clk1);#1; @(posedge clk1);#1; rst=0;
repeat(5) @(posedge clk1);#1;
if(count<3) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
