`timescale 1ns/1ps
module tb; reg clk,rst,load; reg [7:0] data; wire [7:0] out;
circular_shift dut(.clk(clk),.rst(rst),.load(load),.data(data),.out(out));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; load=0; data=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
data=8'h01; load=1; @(posedge clk);#1; load=0;
@(posedge clk);#1; if(out!==8'h80) fail=fail+1;
@(posedge clk);#1; if(out!==8'h40) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
