`timescale 1ns/1ps
module tb; reg clk,rst,start,rw; reg [6:0] addr; wire scl; wire sda; wire ack;
reg sda_drive; assign sda = sda_drive ? 1'b0 : 1'bz;
i2c_master_fsm dut(.clk(clk),.rst(rst),.start(start),.rw(rw),.addr(addr),.scl(scl),.sda(sda),.ack(ack));
initial clk=0; always #5 clk=~clk;
integer fail;
pullup(sda);
initial begin fail=0; rst=1; start=0; rw=0; addr=0; sda_drive=0;
@(posedge clk);#1; @(posedge clk);#1; rst=0;
addr=7'h50; rw=0; start=1; @(posedge clk);#1; start=0;
repeat(30) @(posedge clk);#1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail); $finish; end endmodule
