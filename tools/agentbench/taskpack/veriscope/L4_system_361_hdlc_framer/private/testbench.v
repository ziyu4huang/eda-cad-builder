
`timescale 1ns/1ps
module testbench;
reg clk=0;reg rst=1;reg[7:0]data_in;
reg data_valid,sof,eof;
wire[7:0]frame_out;wire frame_valid;
integer pass_count=0;integer fail_count=0;
always #5 clk=~clk;
hdlc_framer dut(.clk(clk),.rst(rst),
.data_in(data_in),.data_valid(data_valid),
.sof(sof),.eof(eof),
.frame_out(frame_out),.frame_valid(frame_valid));
initial begin data_in=0;data_valid=0;sof=0;eof=0;
#100;rst=0;@(posedge clk);#1;
sof=1;@(posedge clk);#1;sof=0;
if(frame_out===8'h7E&&frame_valid===1)
pass_count=pass_count+1;
else begin fail_count=fail_count+1;
$display("FAIL SOF");end
data_in=8'hAB;data_valid=1;
@(posedge clk);#1;data_valid=0;
if(frame_out===8'hAB&&frame_valid===1)
pass_count=pass_count+1;
else begin fail_count=fail_count+1;
$display("FAIL data");end
data_in=8'hCD;data_valid=1;
@(posedge clk);#1;data_valid=0;
if(frame_out===8'hCD&&frame_valid===1)
pass_count=pass_count+1;
else begin fail_count=fail_count+1;
$display("FAIL data2");end
eof=1;@(posedge clk);#1;eof=0;
if(frame_out===8'h7E&&frame_valid===1)
pass_count=pass_count+1;
else begin fail_count=fail_count+1;
$display("FAIL EOF");end
$display("PASS: %0d",pass_count);
$display("FAIL: %0d",fail_count);
if(fail_count==0)$display("TEST PASSED");
else $display("TEST FAILED");
$finish;end
initial begin #100000;$display("ERROR: timeout");
$display("TEST FAILED");$finish;end
endmodule
