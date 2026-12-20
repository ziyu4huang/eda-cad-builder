`timescale 1ns/1ps
module tb; reg clk,rst,en,d; wire q;
dff_sync_rst_en dut(.clk(clk),.rst(rst),.en(en),.d(d),.q(q));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; en=0; d=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
en=1; d=1; @(posedge clk);#1; if(q!==1) fail=fail+1;
en=0; d=0; @(posedge clk);#1; if(q!==1) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
