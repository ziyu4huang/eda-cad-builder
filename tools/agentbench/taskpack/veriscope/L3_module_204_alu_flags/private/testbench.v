`timescale 1ns/1ps
module tb; reg [7:0] a,b; reg [2:0] op; wire [7:0] result; wire zero,carry,overflow;
alu_flags dut(.a(a),.b(b),.op(op),.result(result),.zero(zero),.carry(carry),.overflow(overflow));
integer fail;
initial begin fail=0;
a=100;b=200;op=0;#10;if(carry!==1)fail=fail+1;
a=0;b=0;op=0;#10;if(!zero)fail=fail+1;
a=127;b=1;op=0;#10;if(!overflow)fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
