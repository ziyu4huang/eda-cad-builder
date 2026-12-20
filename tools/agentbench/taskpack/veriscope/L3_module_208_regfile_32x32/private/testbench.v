`timescale 1ns/1ps
module tb; reg clk,we; reg [4:0] ra1,ra2,wa; reg [31:0] wd; wire [31:0] rd1,rd2;
regfile_32x32 dut(.clk(clk),.we(we),.ra1(ra1),.ra2(ra2),.wa(wa),.wd(wd),.rd1(rd1),.rd2(rd2));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; we=0;
we=1; wa=5; wd=32'hDEADBEEF; @(posedge clk);#1; we=0;
ra1=5; #10; if(rd1!==32'hDEADBEEF) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
