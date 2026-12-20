`timescale 1ns/1ps
module tb; reg [7:0] addr; wire [7:0] dout;
rom_256x8 dut(.addr(addr),.dout(dout));
integer fail,i;
initial begin fail=0;
for(i=0;i<256;i=i+1) begin addr=i;#10;if(dout!==i[7:0])fail=fail+1;end
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
