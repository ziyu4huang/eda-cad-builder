`timescale 1ns/1ps
module tb; reg clk,rst,load; reg [7:0] seed; wire [7:0] out;
lfsr8_galois dut(.clk(clk),.rst(rst),.seed(seed),.load(load),.out(out));
initial clk=0; always #5 clk=~clk;
integer fail,i;
initial begin fail=0; rst=1; load=0; seed=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
for(i=0;i<10;i=i+1) @(posedge clk);#1;
if(out===8'h01) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
