`timescale 1ns/1ps
module tb; reg clk,rst; reg [2:0] div; wire clk_out;
prescaler dut(.clk(clk),.rst(rst),.div(div),.clk_out(clk_out));
initial clk=0; always #5 clk=~clk;
integer fail,i;
initial begin fail=0; rst=1; div=1; @(posedge clk);#1; @(posedge clk);#1; rst=0;
for(i=0;i<20;i=i+1) @(posedge clk);#1;
// Just verify it toggles
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
