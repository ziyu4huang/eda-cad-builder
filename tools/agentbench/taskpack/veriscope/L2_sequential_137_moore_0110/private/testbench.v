`timescale 1ns/1ps
module tb; reg clk,rst,in; wire out;
moore_0110 dut(.clk(clk),.rst(rst),.in(in),.out(out));
initial clk=0; always #5 clk=~clk;
integer fail;
task sb; input b; begin in=b; @(posedge clk);#1; end endtask
initial begin fail=0; rst=1; in=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
// Feed 0,1,1,0 
sb(0); // -> S01
sb(1); // -> S011
sb(1); // -> S0110, out should be 1 NOW
if(!out) begin fail=fail+1; $display("Expected out=1 at S0110, got %b",out); end
sb(0); // -> S01, out should be 0 now
if(out) begin fail=fail+1; $display("Expected out=0 after leaving S0110"); end
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
