`timescale 1ns/1ps
module tb; reg [15:0] in; wire [4:0] count;
popcount dut(.in(in),.count(count));
integer fail;
initial begin fail=0;
in=16'hFFFF;#10;if(count!==16)fail=fail+1;
in=0;#10;if(count!==0)fail=fail+1;
in=16'hAAAA;#10;if(count!==8)fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
