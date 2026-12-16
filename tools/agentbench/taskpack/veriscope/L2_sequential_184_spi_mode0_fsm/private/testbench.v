`timescale 1ns/1ps
module tb; reg clk,rst,start,miso; reg [7:0] mosi_data; wire sclk,mosi,ss,done;
spi_mode0_fsm dut(.clk(clk),.rst(rst),.start(start),.mosi_data(mosi_data),.miso(miso),.sclk(sclk),.mosi(mosi),.ss(ss),.done(done));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; start=0; miso=0; mosi_data=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
if(ss!==1) fail=fail+1;
mosi_data=8'hA5; start=1; @(posedge clk);#1; start=0;
if(ss!==0) fail=fail+1;
repeat(30) @(posedge clk);#1;
if(!done && ss!==1) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
