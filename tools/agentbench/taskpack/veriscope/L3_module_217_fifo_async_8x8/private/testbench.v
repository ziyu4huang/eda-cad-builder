`timescale 1ns/1ps
module tb; reg wr_clk,rd_clk,rst,wr_en,rd_en; reg [7:0] din; wire [7:0] dout; wire full,empty;
fifo_async_8x8 dut(.wr_clk(wr_clk),.rd_clk(rd_clk),.rst(rst),.wr_en(wr_en),.rd_en(rd_en),.din(din),.dout(dout),.full(full),.empty(empty));
initial wr_clk=0; always #5 wr_clk=~wr_clk;
initial rd_clk=0; always #7 rd_clk=~rd_clk;
integer fail;
initial begin fail=0; rst=1; wr_en=0; rd_en=0; din=0;
#30; rst=0; #20;
din=8'hAB; wr_en=1; @(posedge wr_clk);#1; wr_en=0;
#30; rd_en=1; @(posedge rd_clk);#1; rd_en=0;
#10; if(dout!==8'hAB) fail=fail+1;
if(fail==0)$display("TEST PASSED");else $display("TEST FAILED: %0d",fail);$finish;end endmodule
