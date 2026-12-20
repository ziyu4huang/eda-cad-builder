`timescale 1ns/1ps
module tb; reg [7:0] in; reg [2:0] shift; reg dir; wire [7:0] out;
barrel_shifter dut(.in(in),.shift(shift),.dir(dir),.out(out));
integer fail;
initial begin fail=0;
in=8'h0F;shift=4;dir=0;#10;if(out!==8'hF0)fail=fail+1;
in=8'hF0;shift=4;dir=1;#10;if(out!==8'h0F)fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
