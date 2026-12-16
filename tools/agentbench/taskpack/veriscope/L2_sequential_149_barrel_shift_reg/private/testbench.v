`timescale 1ns/1ps
module tb; reg clk,rst,rotate; reg [2:0] shift; reg [7:0] din; wire [7:0] dout;
barrel_shift_reg dut(.clk(clk),.rst(rst),.shift(shift),.rotate(rotate),.din(din),.dout(dout));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; shift=0; rotate=0; din=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
din=8'h0F; shift=4; rotate=0; @(posedge clk);#1; if(dout!==8'hF0) fail=fail+1;
rotate=1; @(posedge clk);#1; if(dout!==8'hF0) fail=fail+1;
din=8'h81; shift=1; rotate=1; @(posedge clk);#1; if(dout!==8'h03) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
