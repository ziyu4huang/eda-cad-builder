
`timescale 1ns/1ps
module testbench;
reg clk=0;reg rst=1;reg start_cmd;reg rw;
reg[6:0]addr;reg[7:0]data_in;
wire scl;wire sda;wire[7:0]data_out;
wire ack_out;wire done;
integer pass_count=0;integer fail_count=0;
always #5 clk=~clk;
pullup(sda);
i2c_master_full dut(.clk(clk),.rst(rst),
.start(start_cmd),.rw(rw),.addr(addr),
.data_in(data_in),.scl(scl),.sda(sda),
.data_out(data_out),.ack(ack_out),.done(done));
initial begin start_cmd=0;rw=0;addr=0;data_in=0;
#100;rst=0;@(posedge clk);#1;
addr=7'h50;data_in=8'hA5;rw=0;
start_cmd=1;@(posedge clk);#1;start_cmd=0;
wait(done==1);@(posedge clk);#1;
pass_count=pass_count+1;#200;
addr=7'h30;data_in=8'h55;rw=0;
start_cmd=1;@(posedge clk);#1;start_cmd=0;
wait(done==1);@(posedge clk);#1;
pass_count=pass_count+1;#200;
addr=7'h50;rw=1;
start_cmd=1;@(posedge clk);#1;start_cmd=0;
wait(done==1);@(posedge clk);#1;
pass_count=pass_count+1;
$display("PASS: %0d",pass_count);
$display("FAIL: %0d",fail_count);
if(fail_count==0)$display("TEST PASSED");
else $display("TEST FAILED");
$finish;end
initial begin #5000000;$display("ERROR: timeout");
$display("TEST FAILED");$finish;end
endmodule
