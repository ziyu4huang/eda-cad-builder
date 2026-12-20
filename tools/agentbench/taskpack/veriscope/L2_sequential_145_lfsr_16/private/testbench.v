`timescale 1ns/1ps
module tb; reg clk,rst,load; reg [15:0] seed; wire [15:0] out;
lfsr_16 dut(.clk(clk),.rst(rst),.seed(seed),.load(load),.out(out));
initial clk=0; always #5 clk=~clk;
integer fail,i;
initial begin fail=0; rst=1; load=0; seed=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
if(out===0) fail=fail+1; // Should be non-zero after reset
seed=16'hBEEF; load=1; @(posedge clk);#1; load=0;
if(out!==16'hBEEF) fail=fail+1;
for(i=0;i<10;i=i+1) @(posedge clk);#1;
if(out===16'hBEEF) fail=fail+1; // Should have shifted
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
