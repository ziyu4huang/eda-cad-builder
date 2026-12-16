`timescale 1ns/1ps
module tb; reg clk,rst; wire [3:0] count; wire tc;
decade_counter_tc dut(.clk(clk),.rst(rst),.count(count),.tc(tc));
initial clk=0; always #5 clk=~clk;
integer fail,i;
initial begin fail=0; rst=1; @(posedge clk);#1; @(posedge clk);#1; rst=0;
for(i=0;i<20;i=i+1) begin @(posedge clk);#1;
  if(count!==((i+1)%10)) fail=fail+1;
  if(tc!==(count==9)) fail=fail+1; end
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
