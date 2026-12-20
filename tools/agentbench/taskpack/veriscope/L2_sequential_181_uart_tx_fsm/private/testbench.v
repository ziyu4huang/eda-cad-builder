`timescale 1ns/1ps
module tb; reg clk,rst,start; reg [7:0] data; wire tx,busy;
uart_tx_fsm dut(.clk(clk),.rst(rst),.start(start),.data(data),.tx(tx),.busy(busy));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; start=0; data=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
if(tx!==1) fail=fail+1; // idle high
data=8'h55; start=1; @(posedge clk);#1; start=0;
if(!busy) fail=fail+1;
repeat(12) @(posedge clk);#1;
if(busy) fail=fail+1; // should be done
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
