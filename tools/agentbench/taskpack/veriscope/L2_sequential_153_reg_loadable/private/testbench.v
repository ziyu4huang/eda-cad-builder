`timescale 1ns/1ps
module tb; reg clk,rst,load; reg [7:0] din; wire [7:0] dout;
reg_loadable dut(.clk(clk),.rst(rst),.load(load),.din(din),.dout(dout));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; load=0; din=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
din=8'hAB; load=1; @(posedge clk);#1; if(dout!==8'hAB) fail=fail+1; load=0;
@(posedge clk);#1; if(dout!==8'hAB) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
