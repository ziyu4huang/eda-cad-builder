
`timescale 1ns/1ps
module testbench;
reg clk=0;reg rst=1;reg[15:0]addr;
reg wr_en;reg[31:0]data_in;
wire[31:0]data_out;wire hit;
integer pass_count=0;integer fail_count=0;
always #5 clk=~clk;
cache_4way_set dut(.clk(clk),.rst(rst),
.addr(addr),.wr_en(wr_en),
.data_in(data_in),.data_out(data_out),.hit(hit));
task wr;input[15:0]a;input[31:0]d;
begin addr=a;data_in=d;wr_en=1;
@(posedge clk);#1;wr_en=0;end endtask
task rd;input[15:0]a;input[31:0]ed;input eh;
begin addr=a;wr_en=0;@(posedge clk);#1;
if(hit===eh&&(eh==0||data_out===ed))
pass_count=pass_count+1;
else begin fail_count=fail_count+1;
$display("FAIL a=%h d=%h h=%b",a,data_out,hit);end
end endtask
initial begin addr=0;wr_en=0;data_in=0;
#100;rst=0;@(posedge clk);#1;
wr(16'h0100,32'h11111111);
wr(16'h0200,32'h22222222);
wr(16'h0300,32'h33333333);
wr(16'h0400,32'h44444444);
rd(16'h0100,32'h11111111,1);
rd(16'h0200,32'h22222222,1);
rd(16'h0300,32'h33333333,1);
rd(16'h0400,32'h44444444,1);
wr(16'h0500,32'h55555555);
rd(16'h0500,32'h55555555,1);
rd(16'hFF00,32'h0,0);
$display("PASS: %0d",pass_count);
$display("FAIL: %0d",fail_count);
if(fail_count==0)$display("TEST PASSED");
else $display("TEST FAILED");
$finish;end
initial begin #100000;$display("ERROR: timeout");
$display("TEST FAILED");$finish;end
endmodule
