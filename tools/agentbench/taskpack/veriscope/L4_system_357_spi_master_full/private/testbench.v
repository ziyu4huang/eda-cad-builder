
`timescale 1ns/1ps
module testbench;
reg clk=0;reg rst=1;reg[7:0]tx_data;reg start;
wire mosi,sclk,ss;wire[7:0]rx_data;wire done;
integer pass_count=0;integer fail_count=0;
always #5 clk=~clk;
spi_master_full dut(.clk(clk),.rst(rst),
.tx_data(tx_data),.start(start),
.miso(mosi),.mosi(mosi),.sclk(sclk),.ss(ss),
.rx_data(rx_data),.done(done));
initial begin tx_data=0;start=0;
#100;rst=0;@(posedge clk);#1;
if(ss===1)pass_count=pass_count+1;
else begin fail_count=fail_count+1;
$display("FAIL ss");end
tx_data=8'hA5;start=1;
@(posedge clk);#1;start=0;
wait(done==1);@(posedge clk);#1;
if(rx_data===8'hA5)pass_count=pass_count+1;
else begin fail_count=fail_count+1;
$display("FAIL rx=%h",rx_data);end
#100;tx_data=8'h3C;start=1;
@(posedge clk);#1;start=0;
wait(done==1);@(posedge clk);#1;
if(rx_data===8'h3C)pass_count=pass_count+1;
else begin fail_count=fail_count+1;
$display("FAIL2");end
$display("PASS: %0d",pass_count);
$display("FAIL: %0d",fail_count);
if(fail_count==0)$display("TEST PASSED");
else $display("TEST FAILED");
$finish;end
initial begin #5000000;$display("ERROR: timeout");
$display("TEST FAILED");$finish;end
endmodule
