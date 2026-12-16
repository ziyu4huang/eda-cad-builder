`timescale 1ns/1ps
module testbench;
reg clk=0;reg rst=1;reg[1:0]data;reg data_valid;wire[7:0]i_out,q_out;
integer pass_count=0;integer fail_count=0;
always #5 clk=~clk;
qpsk_mod dut(.clk(clk),.rst(rst),.data(data),.data_valid(data_valid),.i_out(i_out),.q_out(q_out));
task check;input[1:0]d;input[7:0]ei;input[7:0]eq;
begin data=d;data_valid=1;@(posedge clk);#1;
if(i_out===ei&&q_out===eq)pass_count=pass_count+1;
else begin fail_count=fail_count+1;$display("FAIL d=%b i=%h q=%h",d,i_out,q_out);end
data_valid=0;end endtask
initial begin data=0;data_valid=0;#100;rst=0;@(posedge clk);#1;
if(i_out===8'd0&&q_out===8'd0)pass_count=pass_count+1;
else begin fail_count=fail_count+1;$display("FAIL reset");end
check(2'd0,8'h7F,8'h7F);check(2'd1,8'h81,8'h7F);
check(2'd2,8'h7F,8'h81);check(2'd3,8'h81,8'h81);
data=2'd0;data_valid=1;@(posedge clk);#1;
data_valid=0;data=2'd3;@(posedge clk);#1;
if(i_out===8'h7F&&q_out===8'h7F)pass_count=pass_count+1;
else begin fail_count=fail_count+1;$display("FAIL hold");end
$display("PASS: %0d",pass_count);$display("FAIL: %0d",fail_count);
if(fail_count==0)$display("TEST PASSED");else $display("TEST FAILED");
$finish;end
initial begin #100000;$display("ERROR: timeout");$display("TEST FAILED");$finish;end
endmodule
