`timescale 1ns/1ps
module tb; reg clk,scan_en,scan_in; reg [7:0] data_in; wire scan_out; wire [7:0] data_out;
scan_chain dut(.clk(clk),.scan_en(scan_en),.scan_in(scan_in),.data_in(data_in),.scan_out(scan_out),.data_out(data_out));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; scan_en=0; scan_in=0; data_in=8'hA5;
@(posedge clk);#1; if(data_out!==8'hA5) fail=fail+1;
scan_en=1; scan_in=1; @(posedge clk);#1; @(posedge clk);#1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
