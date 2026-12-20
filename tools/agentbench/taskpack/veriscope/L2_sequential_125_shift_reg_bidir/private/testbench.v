`timescale 1ns/1ps
module tb; reg clk,rst,dir,si; wire [7:0] po;
shift_reg_bidir dut(.clk(clk),.rst(rst),.dir(dir),.si(si),.po(po));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; dir=0; si=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
si=1; dir=0; @(posedge clk);#1; if(po!==8'h01) fail=fail+1; // left shift in 1
@(posedge clk);#1; if(po!==8'h03) fail=fail+1;
si=0; dir=1; @(posedge clk);#1; if(po!==8'h01) fail=fail+1; // right shift
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
