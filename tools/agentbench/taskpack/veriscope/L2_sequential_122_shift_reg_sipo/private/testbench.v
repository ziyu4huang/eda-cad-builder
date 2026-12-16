`timescale 1ns/1ps
module tb; reg clk,rst,si; wire [7:0] po;
shift_reg_sipo dut(.clk(clk),.rst(rst),.si(si),.po(po));
initial clk=0; always #5 clk=~clk;
integer fail,i; reg [7:0] exp;
initial begin fail=0; rst=1; si=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
exp=0;
for(i=0;i<8;i=i+1) begin si=i[0]; exp={si,exp[7:1]}; @(posedge clk);#1;
  if(po!==exp) fail=fail+1; end
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
