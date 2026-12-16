`timescale 1ns/1ps
module tb; reg clk,rst; reg [3:0] req; wire [3:0] grant;
arbiter_4way dut(.clk(clk),.rst(rst),.req(req),.grant(grant));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; req=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
req=4'b1010; @(posedge clk);#1; if(grant!==4'b0010) fail=fail+1;
req=4'b1100; @(posedge clk);#1; if(grant!==4'b0100) fail=fail+1;
req=4'b0001; @(posedge clk);#1; if(grant!==4'b0001) fail=fail+1;
req=0; @(posedge clk);#1; if(grant!==0) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
