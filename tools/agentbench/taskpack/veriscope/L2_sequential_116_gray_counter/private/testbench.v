`timescale 1ns/1ps
module tb; reg clk,rst; wire [3:0] count;
gray_counter dut(.clk(clk),.rst(rst),.count(count));
initial clk=0; always #5 clk=~clk;
integer fail,i; reg [3:0] exp, bin;
initial begin fail=0; rst=1; @(posedge clk);#1; @(posedge clk);#1; rst=0;
for(i=1;i<=16;i=i+1) begin @(posedge clk);#1;
  bin=i[3:0]; exp=bin^(bin>>1);
  if(count!==exp) begin fail=fail+1; $display("FAIL i=%0d count=%b exp=%b",i,count,exp); end end
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
