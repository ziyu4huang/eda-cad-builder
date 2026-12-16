`timescale 1ns/1ps
module tb; reg clk,rst,in; reg [2:0] delay; wire out;
prog_delay dut(.clk(clk),.rst(rst),.delay(delay),.in(in),.out(out));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; in=0; delay=2; @(posedge clk);#1; @(posedge clk);#1; rst=0;
in=1; @(posedge clk);#1; in=0; @(posedge clk);#1; @(posedge clk);#1;
if(out!==1) fail=fail+1;
@(posedge clk);#1; if(out!==0) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
