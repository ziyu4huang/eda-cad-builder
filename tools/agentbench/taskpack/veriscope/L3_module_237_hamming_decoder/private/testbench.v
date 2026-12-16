`timescale 1ns/1ps
module tb; reg [6:0] code; wire [3:0] data; wire error, corrected;
hamming_decoder dut(.code(code),.data(data),.error(error),.corrected(corrected));
integer fail;
initial begin fail=0;
code=7'b0000000;#10;if(data!==0||error)fail=fail+1;
code=7'b0000100;#10; // data bit 0 = 1
code=7'b0000101;#10; // flip bit 0 -> error
if(!error)fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
