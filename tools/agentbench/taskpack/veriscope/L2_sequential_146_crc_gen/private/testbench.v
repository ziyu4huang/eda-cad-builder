`timescale 1ns/1ps
module tb; reg clk,rst,valid; reg [7:0] data; wire [7:0] crc;
crc_gen dut(.clk(clk),.rst(rst),.data(data),.valid(valid),.crc(crc));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; valid=0; data=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
data=8'h31; valid=1; @(posedge clk);#1; valid=0; @(posedge clk);#1;
if(crc===8'hFF) fail=fail+1; // Should have changed
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
