`timescale 1ns/1ps
module tb; reg [3:0] data; wire [6:0] code;
hamming_encoder dut(.data(data),.code(code));
integer fail;
initial begin fail=0;
data=4'b0000;#10;if(code!==7'b0000000)fail=fail+1;
data=4'b1111;#10; // all data bits set
data=4'b0001;#10;if(code[2]!==1)fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
