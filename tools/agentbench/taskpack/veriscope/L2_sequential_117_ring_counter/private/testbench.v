`timescale 1ns/1ps
module tb; reg clk,rst; wire [7:0] count;
ring_counter dut(.clk(clk),.rst(rst),.count(count));
initial clk=0; always #5 clk=~clk;
integer fail,i; reg [7:0] exp;
initial begin fail=0; rst=1; @(posedge clk);#1; @(posedge clk);#1; rst=0;
exp=8'b00000001;
for(i=0;i<8;i=i+1) begin
  exp={exp[0],exp[7:1]}; @(posedge clk);#1;
  if(count!==exp) fail=fail+1; end
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
