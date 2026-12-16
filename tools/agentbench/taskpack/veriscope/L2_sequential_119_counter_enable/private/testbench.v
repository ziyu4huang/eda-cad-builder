`timescale 1ns/1ps
module tb; reg clk,rst,en; wire [3:0] count;
counter_enable dut(.clk(clk),.rst(rst),.en(en),.count(count));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; en=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
en=1; @(posedge clk);#1; if(count!==1) fail=fail+1;
@(posedge clk);#1; if(count!==2) fail=fail+1;
en=0; @(posedge clk);#1; if(count!==2) fail=fail+1;
en=1; @(posedge clk);#1; if(count!==3) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
