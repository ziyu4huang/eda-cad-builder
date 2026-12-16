`timescale 1ns/1ps
module tb; reg clk,we_a,we_b; reg [5:0] addr_a,addr_b; reg [15:0] din_a,din_b; wire [15:0] dout_a,dout_b;
ram_dual_64x16 dut(.clk(clk),.we_a(we_a),.we_b(we_b),.addr_a(addr_a),.addr_b(addr_b),.din_a(din_a),.din_b(din_b),.dout_a(dout_a),.dout_b(dout_b));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; we_a=0; we_b=0;
we_a=1; addr_a=5; din_a=16'h1234; @(posedge clk);#1; we_a=0;
addr_a=5; @(posedge clk);#1; if(dout_a!==16'h1234) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
