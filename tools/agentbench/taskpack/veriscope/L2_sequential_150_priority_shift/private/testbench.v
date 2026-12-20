`timescale 1ns/1ps
module tb; reg clk,rst,load; reg [7:0] pri_in; wire shift_out;
priority_shift dut(.clk(clk),.rst(rst),.pri_in(pri_in),.load(load),.shift_out(shift_out));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; load=0; pri_in=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
pri_in=8'hA0; load=1; @(posedge clk);#1; load=0;
// After load: sr=A0=10100000, shift_out=sr[7]=1
if(shift_out!==1) begin fail=fail+1; $display("F1: so=%b",shift_out); end
@(posedge clk);#1; // sr shifts left: 01000000, shift_out=1 (from previous sr[7]=1)
// Actually: at posedge, shift_out<=sr[7], sr<={sr[6:0],0}
// sr was A0=10100000 after load. At next posedge: shift_out<=1, sr<=01000000
// After that posedge: shift_out=1
// Next posedge: shift_out<=sr[7]=0, sr<=10000000... wait sr is 01000000, sr[7]=0
if(shift_out!==1) begin fail=fail+1; $display("F2: so=%b",shift_out); end
@(posedge clk);#1; // shift_out <= sr[7]=0
if(shift_out!==0) begin fail=fail+1; $display("F3: so=%b",shift_out); end
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
