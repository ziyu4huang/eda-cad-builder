`timescale 1ns/1ps
module tb; reg clk,rst; reg [3:0] be; reg [31:0] din; wire [31:0] dout;
reg_byte_en dut(.clk(clk),.rst(rst),.be(be),.din(din),.dout(dout));
initial clk=0; always #5 clk=~clk;
integer fail;
initial begin fail=0; rst=1; be=0; din=0; @(posedge clk);#1; @(posedge clk);#1; rst=0;
din=32'hDEADBEEF; be=4'b0101; @(posedge clk);#1;
if(dout!==32'h00AD00EF) fail=fail+1;
be=4'b1010; @(posedge clk);#1;
if(dout!==32'hDEADBEEF) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
