`timescale 1ns/1ps
module tb; reg clk,rst; reg [1:0] coin; wire [3:0] time_left; wire expired;
parking_meter dut(.clk(clk),.rst(rst),.coin(coin),.time_left(time_left),.expired(expired));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; coin=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
coin=2'b01; @(posedge clk);#1; coin=0; if(time_left==0) fail=fail+1;
repeat(5) @(posedge clk);#1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
