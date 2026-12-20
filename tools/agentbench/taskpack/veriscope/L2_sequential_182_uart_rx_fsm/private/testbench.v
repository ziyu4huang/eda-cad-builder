`timescale 1ns/1ps
module tb; reg clk,rst,rx; wire [7:0] data; wire valid;
uart_rx_fsm dut(.clk(clk),.rst(rst),.rx(rx),.data(data),.valid(valid));
initial clk=0; always #5 clk=~clk;
integer fail,i;
reg [7:0] tx_data;
initial begin fail=0; rst=1; rx=1; @(posedge clk);#1; @(posedge clk);#1; rst=0;
tx_data=8'hA5; rx=0; @(posedge clk);#1; // start bit
for(i=0;i<8;i=i+1) begin rx=tx_data[i]; @(posedge clk);#1; end
rx=1; @(posedge clk);#1; // stop
if(!valid) fail=fail+1;
if(data!==8'hA5) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
