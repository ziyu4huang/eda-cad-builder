`timescale 1ns/1ps
module tb; reg clk,rst; reg [7:0] pi; wire [7:0] po;
shift_reg_pipo dut(.clk(clk),.rst(rst),.pi(pi),.po(po));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; pi=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
pi=8'hAB; @(posedge clk);#1; if(po!==8'hAB) fail=fail+1;
pi=8'h55; @(posedge clk);#1; if(po!==8'h55) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
