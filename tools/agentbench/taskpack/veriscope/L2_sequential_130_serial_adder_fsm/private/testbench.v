`timescale 1ns/1ps
module tb; reg clk,rst,a,b; wire sum,carry;
serial_adder_fsm dut(.clk(clk),.rst(rst),.a(a),.b(b),.sum(sum),.carry(carry));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; a=0; b=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
a=1; b=1; @(posedge clk);#1; if(sum!==0) fail=fail+1; // 1+1=10, sum=0
a=0; b=0; @(posedge clk);#1; if(sum!==1) fail=fail+1; // carry in from prev
a=1; b=0; @(posedge clk);#1; if(sum!==1) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
