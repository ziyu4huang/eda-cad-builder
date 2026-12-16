`timescale 1ns/1ps
module tb; reg [7:0] binary; wire [7:0] gray;
gray_converter dut(.binary(binary),.gray(gray));
integer fail,i;
initial begin fail=0;
for(i=0;i<256;i=i+1) begin binary=i;#10;if(gray!==(i^(i>>1)))fail=fail+1;end
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
