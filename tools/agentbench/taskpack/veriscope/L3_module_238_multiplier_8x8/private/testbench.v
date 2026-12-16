`timescale 1ns/1ps
module tb; reg [7:0] a,b; wire [15:0] product;
multiplier_8x8 dut(.a(a),.b(b),.product(product));
integer fail,i;
initial begin fail=0;
a=0;b=0;#10;if(product!==0)fail=fail+1;
a=255;b=255;#10;if(product!==16'd65025)fail=fail+1;
a=12;b=13;#10;if(product!==156)fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
