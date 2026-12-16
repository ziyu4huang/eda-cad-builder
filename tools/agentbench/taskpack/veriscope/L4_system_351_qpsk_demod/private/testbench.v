`timescale 1ns/1ps
module testbench;
reg clk=0;reg rst=1;reg[7:0]i_in,q_in;reg valid_in;
wire[1:0]data;wire valid_out;
integer pass_count=0;integer fail_count=0;
always #5 clk=~clk;
qpsk_demod dut(.clk(clk),.rst(rst),.i_in(i_in),.q_in(q_in),.valid_in(valid_in),.data(data),.valid_out(valid_out));
task check;input[7:0]ii;input[7:0]qi;input[1:0]exp;
begin i_in=ii;q_in=qi;valid_in=1;@(posedge clk);#1;
if(data===exp&&valid_out===1'b1)pass_count=pass_count+1;
else begin fail_count=fail_count+1;$display("FAIL i=%h q=%h data=%b exp=%b vo=%b",ii,qi,data,exp,valid_out);end
valid_in=0;end endtask
initial begin i_in=0;q_in=0;valid_in=0;
#100;rst=0;@(posedge clk);#1;
check(8'h7F,8'h7F,2'b00);
check(8'h81,8'h7F,2'b10);
check(8'h7F,8'h81,2'b01);
check(8'h81,8'h81,2'b11);
valid_in=0;@(posedge clk);#1;
if(valid_out===1'b0)pass_count=pass_count+1;
else begin fail_count=fail_count+1;$display("FAIL valid_out not low");end
$display("PASS: %0d",pass_count);$display("FAIL: %0d",fail_count);
if(fail_count==0)$display("TEST PASSED");else $display("TEST FAILED");
$finish;end
initial begin #100000;$display("ERROR: timeout");$display("TEST FAILED");$finish;end
endmodule
