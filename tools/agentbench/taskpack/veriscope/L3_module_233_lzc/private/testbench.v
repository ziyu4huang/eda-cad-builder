`timescale 1ns/1ps
module tb; reg [15:0] in; wire [4:0] count;
lzc dut(.in(in),.count(count));
integer fail;
initial begin fail=0;
in=16'h8000;#10;if(count!==0)fail=fail+1;
in=16'h0001;#10;if(count!==15)fail=fail+1;
in=0;#10;if(count!==16)fail=fail+1;
in=16'h0100;#10;if(count!==7)fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
