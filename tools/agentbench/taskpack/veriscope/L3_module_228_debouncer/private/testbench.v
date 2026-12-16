`timescale 1ns/1ps
module tb; reg clk,rst,btn_in; wire btn_out;
debouncer dut(.clk(clk),.rst(rst),.btn_in(btn_in),.btn_out(btn_out));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; btn_in=0; @(posedge clk);#1;@(posedge clk);#1; rst=0;
btn_in=1; repeat(20) @(posedge clk);#1;
if(btn_out!==1) fail=fail+1;
btn_in=0; repeat(20) @(posedge clk);#1;
if(btn_out!==0) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
