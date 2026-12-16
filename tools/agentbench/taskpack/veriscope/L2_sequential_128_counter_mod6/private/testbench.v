`timescale 1ns/1ps
module tb; reg clk,rst; wire [2:0] count;
counter_mod6 dut(.clk(clk),.rst(rst),.count(count));
initial clk=0; always #5 clk=~clk;
integer fail,i;
initial begin fail=0; rst=1; @(posedge clk);#1; @(posedge clk);#1; rst=0;
for(i=0;i<12;i=i+1) begin @(posedge clk);#1;
  if(count!==((i+1)%6)) fail=fail+1; end
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
