`timescale 1ns/1ps
module tb; reg clk,rst; reg [3:0] code; reg enter; wire unlock;
door_lock_fsm dut(.clk(clk),.rst(rst),.code(code),.enter(enter),.unlock(unlock));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; code=0; enter=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
code=4; enter=1; @(posedge clk);#1; enter=0; @(posedge clk);#1;
code=2; enter=1; @(posedge clk);#1; enter=0; @(posedge clk);#1;
code=7; enter=1; @(posedge clk);#1; if(!unlock) fail=fail+1;
enter=0; @(posedge clk);#1;
// Wrong code
code=1; enter=1; @(posedge clk);#1; enter=0; @(posedge clk);#1;
code=2; enter=1; @(posedge clk);#1; enter=0; @(posedge clk);#1;
code=7; enter=1; @(posedge clk);#1; if(unlock) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
