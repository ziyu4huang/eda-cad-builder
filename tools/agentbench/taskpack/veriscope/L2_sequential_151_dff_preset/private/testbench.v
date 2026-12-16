`timescale 1ns/1ps
module tb; reg clk,preset,d; wire q;
dff_preset dut(.clk(clk),.preset(preset),.d(d),.q(q));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; preset=1; d=0; @(posedge clk);#1; 
if(q!==1) begin fail=fail+1; $display("F1"); end
preset=0; d=0; @(posedge clk);#1;
if(q!==0) begin fail=fail+1; $display("F2: q=%b",q); end
d=1; @(posedge clk);#1;
if(q!==1) begin fail=fail+1; $display("F3: q=%b",q); end
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
