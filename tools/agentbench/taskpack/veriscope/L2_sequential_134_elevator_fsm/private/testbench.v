`timescale 1ns/1ps
module tb; reg clk,rst; reg [2:0] request; wire [1:0] current_floor; wire moving;
elevator_fsm dut(.clk(clk),.rst(rst),.request(request),.current_floor(current_floor),.moving(moving));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; request=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
if(current_floor!==0) fail=fail+1;
request=3'b100; @(posedge clk);#1; if(!moving) fail=fail+1;
@(posedge clk);#1; if(current_floor!==2) fail=fail+1;
request=3'b001; @(posedge clk);#1; if(!moving) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
