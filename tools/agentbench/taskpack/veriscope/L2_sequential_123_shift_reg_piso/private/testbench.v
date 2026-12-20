`timescale 1ns/1ps
module tb; reg clk,rst,load; reg [7:0] pi; wire so;
shift_reg_piso dut(.clk(clk),.rst(rst),.load(load),.pi(pi),.so(so));
initial clk=0; always #5 clk=~clk;
integer fail,i;
initial begin fail=0; rst=1; load=0; pi=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
pi=8'hA5; load=1; @(posedge clk);#1; load=0;
// Should shift out MSB first: 1,0,1,0,0,1,0,1
if(so!==1) fail=fail+1; @(posedge clk);#1;
if(so!==0) fail=fail+1; @(posedge clk);#1;
if(so!==1) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
