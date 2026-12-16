`timescale 1ns/1ps
module tb; reg clk,rst,up; wire [3:0] count;
bcd_updown dut(.clk(clk),.rst(rst),.up(up),.count(count));
initial clk=0; always #5 clk=~clk;
integer fail,i;
initial begin fail=0; rst=1; up=1; @(posedge clk);#1; @(posedge clk);#1; rst=0;
for(i=0;i<10;i=i+1) begin @(posedge clk);#1;
  if(count!==((i+1)%10)) fail=fail+1; end
up=0; @(posedge clk);#1; if(count!==9) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
