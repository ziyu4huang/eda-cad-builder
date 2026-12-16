
`timescale 1ns/1ps
module testbench;
reg clk=0;reg rst=1;reg[7:0]frame_in;reg frame_valid;
wire[7:0]data_out;wire data_valid,sof_out,eof_out;
integer pass_count=0;integer fail_count=0;
always #5 clk=~clk;
hdlc_deframer dut(.clk(clk),.rst(rst),
.frame_in(frame_in),.frame_valid(frame_valid),
.data_out(data_out),.data_valid(data_valid),
.sof(sof_out),.eof(eof_out));
initial begin frame_in=0;frame_valid=0;
#100;rst=0;@(posedge clk);#1;
frame_in=8'h7E;frame_valid=1;
@(posedge clk);#1;frame_valid=0;
if(sof_out===1)pass_count=pass_count+1;
else begin fail_count=fail_count+1;
$display("FAIL SOF");end
frame_in=8'hAB;frame_valid=1;
@(posedge clk);#1;frame_valid=0;
if(data_out===8'hAB&&data_valid===1)
pass_count=pass_count+1;
else begin fail_count=fail_count+1;
$display("FAIL data");end
frame_in=8'h7E;frame_valid=1;
@(posedge clk);#1;frame_valid=0;
if(eof_out===1)pass_count=pass_count+1;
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
