`timescale 1ns/1ps
module tb; reg clk,rst,pulse; wire [7:0] width;
pulse_width_counter dut(.clk(clk),.rst(rst),.pulse(pulse),.width(width));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; pulse=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
pulse=1; @(posedge clk);#1; @(posedge clk);#1; @(posedge clk);#1;
if(width!==3) fail=fail+1;
pulse=0; @(posedge clk);#1; if(width!==0) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
