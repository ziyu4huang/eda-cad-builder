`timescale 1ns/1ps
module tb; reg [31:0] a,b; reg [2:0] op; wire [31:0] result; wire zero;
alu_32bit dut(.a(a),.b(b),.op(op),.result(result),.zero(zero));
integer fail;
initial begin fail=0;
a=10;b=20;op=0;#10;if(result!==30)fail=fail+1;
a=30;b=10;op=1;#10;if(result!==20)fail=fail+1;
a=32'hFF;b=32'h0F;op=2;#10;if(result!==32'h0F)fail=fail+1;
a=0;b=0;op=0;#10;if(!zero)fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
