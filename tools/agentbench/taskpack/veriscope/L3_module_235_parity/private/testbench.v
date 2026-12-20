`timescale 1ns/1ps
module tb; reg [7:0] data; reg parity_in; wire parity_out, error;
parity dut(.data(data),.parity_in(parity_in),.parity_out(parity_out),.error(error));
integer fail;
initial begin fail=0;
data=8'hFF;parity_in=0;#10;if(parity_out!==0||error!==0)fail=fail+1;
data=8'h01;parity_in=0;#10;if(parity_out!==1||error!==1)fail=fail+1;
data=8'h01;parity_in=1;#10;if(error!==0)fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
