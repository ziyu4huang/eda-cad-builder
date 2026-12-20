`timescale 1ns/1ps
module tb; reg [7:0] in; wire [2:0] out; wire valid;
priority_encoder dut(.in(in),.out(out),.valid(valid));
integer fail;
initial begin fail=0;
in=8'h80;#10;if(out!==7||!valid)fail=fail+1;
in=8'h01;#10;if(out!==0||!valid)fail=fail+1;
in=0;#10;if(valid)fail=fail+1;
in=8'h44;#10;if(out!==6)fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
