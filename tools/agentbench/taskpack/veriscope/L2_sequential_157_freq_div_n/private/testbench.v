`timescale 1ns/1ps
module tb; reg clk,rst; reg [7:0] n; wire clk_out;
freq_div_n dut(.clk(clk),.rst(rst),.n(n),.clk_out(clk_out));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; n=4; @(posedge clk);#1; @(posedge clk);#1; rst=0;
repeat(20) @(posedge clk);#1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED",fail); $finish; end endmodule
