`timescale 1ns/1ps
module tb; reg clk,we; reg [2:0] ra1,ra2,wa; reg [7:0] wd; wire [7:0] rd1,rd2;
regfile_forward dut(.clk(clk),.we(we),.ra1(ra1),.ra2(ra2),.wa(wa),.wd(wd),.rd1(rd1),.rd2(rd2));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0;
we=1; wa=2; wd=8'h42; ra1=2; #1; if(rd1!==8'h42) fail=fail+1; // forwarding
@(posedge clk);#1; we=0; #1; if(rd1!==8'h42) fail=fail+1; // from reg
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
