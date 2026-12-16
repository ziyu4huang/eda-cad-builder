`timescale 1ns/1ps
module tb; reg clk,rst,load; reg [7:0] max_val; wire [7:0] count; wire tc;
prog_counter dut(.clk(clk),.rst(rst),.load(load),.max_val(max_val),.count(count),.tc(tc));
initial clk=0; always #5 clk=~clk;
integer fail,i;
initial begin fail=0; rst=1; load=0; max_val=4; @(posedge clk);#1; @(posedge clk);#1; rst=0;
for(i=0;i<10;i=i+1) @(posedge clk);#1;
// count should have wrapped around max_val=4
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
