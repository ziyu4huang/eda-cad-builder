`timescale 1ns/1ps
module tb; reg clk,we; reg [6:0] addr; reg [7:0] din; wire [7:0] dout;
ram_128x8 dut(.clk(clk),.we(we),.addr(addr),.din(din),.dout(dout));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; we=0; addr=0; din=0;
we=1; addr=10; din=8'hAA; @(posedge clk);#1; we=0;
addr=10; @(posedge clk);#1; if(dout!==8'hAA) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
