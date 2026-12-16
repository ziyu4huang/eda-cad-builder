`timescale 1ns/1ps
module testbench;
reg clk=0;reg rst=1;
reg[7:0]tx_data;reg tx_start;
wire tx_out;wire[7:0]rx_data;
wire rx_valid;wire tx_busy;
integer pass_count=0;integer fail_count=0;
always #5 clk=~clk;
uart_full dut(.clk(clk),.rst(rst),
.tx_data(tx_data),.tx_start(tx_start),
.rx(tx_out),.tx(tx_out),
.rx_data(rx_data),.rx_valid(rx_valid),.tx_busy(tx_busy));
initial begin
tx_data=0;tx_start=0;
#100;rst=0;@(posedge clk);#1;
tx_data=8'hA5;tx_start=1;
@(posedge clk);#1;tx_start=0;
wait(rx_valid==1);@(posedge clk);#1;
if(rx_data===8'hA5)pass_count=pass_count+1;
else begin fail_count=fail_count+1;$display("FAIL rx=%h",rx_data);end
wait(tx_busy==0);#100;
tx_data=8'h3C;tx_start=1;
@(posedge clk);#1;tx_start=0;
wait(rx_valid==1);@(posedge clk);#1;
if(rx_data===8'h3C)pass_count=pass_count+1;
else begin fail_count=fail_count+1;$display("FAIL2");end
$display("PASS: %0d",pass_count);
$display("FAIL: %0d",fail_count);
if(fail_count==0)$display("TEST PASSED");
else $display("TEST FAILED");
$finish;end
initial begin #10000000;$display("ERROR: timeout");$display("TEST FAILED");$finish;end
endmodule
