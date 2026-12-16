`timescale 1ns/1ps
module tb; reg clk,rst; reg [7:0] duty; wire pwm_out;
pwm_generator dut(.clk(clk),.rst(rst),.duty(duty),.pwm_out(pwm_out));
initial clk=0; always #5 clk=~clk;
integer fail,i,high_cnt;
initial begin fail=0; rst=1; duty=128; @(posedge clk);#1;@(posedge clk);#1; rst=0;
high_cnt=0; for(i=0;i<256;i=i+1) begin @(posedge clk);#1; if(pwm_out) high_cnt=high_cnt+1; end
if(high_cnt<120||high_cnt>136) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
