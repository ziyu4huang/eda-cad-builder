`timescale 1ns/1ps
module tb; reg clk,rst; reg [1:0] mode; reg si; reg [7:0] pi; wire [7:0] po;
shift_reg_universal dut(.clk(clk),.rst(rst),.mode(mode),.si(si),.pi(pi),.po(po));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; mode=0; si=0; pi=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
pi=8'hAA; mode=2'b11; @(posedge clk);#1; if(po!==8'hAA) fail=fail+1;
mode=2'b01; si=1; @(posedge clk);#1; if(po!==8'h55) fail=fail+1;
mode=2'b10; si=0; @(posedge clk);#1; if(po!==8'h2A) fail=fail+1;
mode=2'b00; @(posedge clk);#1; if(po!==8'h2A) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
