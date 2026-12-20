`timescale 1ns/1ps
module tb; reg clk,we; reg [3:0] ra1,ra2,wa; reg [15:0] wd; wire [15:0] rd1,rd2;
regfile_16x16 dut(.clk(clk),.we(we),.ra1(ra1),.ra2(ra2),.wa(wa),.wd(wd),.rd1(rd1),.rd2(rd2));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; we=0; wa=0; wd=0; ra1=0; ra2=0;
we=1; wa=3; wd=16'hABCD; @(posedge clk);#1; we=0;
ra1=3; #10; if(rd1!==16'hABCD) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
