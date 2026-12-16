`timescale 1ns/1ps
module tb; reg clk,rst,a,b; wire out;
abro_detector dut(.clk(clk),.rst(rst),.a(a),.b(b),.out(out));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; a=0; b=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
a=1; b=0; @(posedge clk);#1; a=0; if(out) fail=fail+1;
b=1; @(posedge clk);#1; b=0; if(!out) fail=fail+1;
@(posedge clk);#1; if(out) fail=fail+1; // should clear
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
