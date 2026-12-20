
`timescale 1ns/1ps
module testbench;
reg clk=0;reg rst=1;
reg[10:0]tx_id;reg[63:0]tx_data;reg tx_start;
wire can_tx;wire[10:0]rx_id;
wire[63:0]rx_data;wire rx_valid;
integer pass_count=0;integer fail_count=0;
always #5 clk=~clk;
can_basic dut(.clk(clk),.rst(rst),
.tx_id(tx_id),.tx_data(tx_data),
.tx_start(tx_start),.can_tx(can_tx),
.can_rx(can_tx),.rx_id(rx_id),
.rx_data(rx_data),.rx_valid(rx_valid));
initial begin tx_id=0;tx_data=0;tx_start=0;
#100;rst=0;@(posedge clk);#1;
tx_id=11'h7FF;
tx_data=64'hDEADBEEFCAFEBABE;
tx_start=1;@(posedge clk);#1;tx_start=0;
wait(rx_valid==1);@(posedge clk);#1;
if(rx_id===11'h7FF&&
rx_data===64'hDEADBEEFCAFEBABE)
pass_count=pass_count+1;
else begin fail_count=fail_count+1;
$display("FAIL1 id=%h d=%h",rx_id,rx_data);end
#500;tx_id=11'h123;tx_data=64'h0;
tx_start=1;@(posedge clk);#1;tx_start=0;
wait(rx_valid==1);@(posedge clk);#1;
if(rx_id===11'h123&&rx_data===64'h0)
pass_count=pass_count+1;
else begin fail_count=fail_count+1;
$display("FAIL2");end
$display("PASS: %0d",pass_count);
$display("FAIL: %0d",fail_count);
if(fail_count==0)$display("TEST PASSED");
else $display("TEST FAILED");
$finish;end
initial begin #5000000;$display("ERROR: timeout");
$display("TEST FAILED");$finish;end
endmodule
