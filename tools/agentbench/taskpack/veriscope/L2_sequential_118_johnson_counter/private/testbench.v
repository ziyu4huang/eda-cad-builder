`timescale 1ns/1ps
module tb; reg clk,rst; wire [3:0] count;
johnson_counter dut(.clk(clk),.rst(rst),.count(count));
initial clk=0; always #5 clk=~clk;
integer fail,i; reg [3:0] exp;
initial begin fail=0; rst=1; @(posedge clk);#1; @(posedge clk);#1; rst=0;
exp=4'b0000;
for(i=0;i<8;i=i+1) begin
  exp={~exp[0],exp[3:1]}; @(posedge clk);#1;
  if(count!==exp) fail=fail+1; end
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
