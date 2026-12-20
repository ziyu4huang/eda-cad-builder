module top_module(
	input clk,
	input reset,
	output reg [9:0] q);
	
	always @(posedge clk)
		if (reset || q == 998) // Changed comparison from 999 to 998
			q <= 0;
		else
			q <= q+1;
	
endmodule
