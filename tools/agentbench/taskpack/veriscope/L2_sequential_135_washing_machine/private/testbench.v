`timescale 1ns/1ps
module tb; reg clk,rst,start; reg [1:0] mode; wire [2:0] state; wire done;
washing_machine dut(.clk(clk),.rst(rst),.start(start),.mode(mode),.state(state),.done(done));
initial clk=0; always #5 clk=~clk;
integer fail,i;
initial begin fail=0; rst=1; start=0; mode=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
if(state!==0) fail=fail+1;
start=1; @(posedge clk);#1; start=0;
for(i=0;i<30;i=i+1) @(posedge clk);#1;
if(!done && state!==5 && state!==0) fail=fail+1; // should be done by now
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
