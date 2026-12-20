module top_module(
	input clk,
	input reset,
	output reg [9:0] q);
	
	always @(posedge clk)
		if (reset || q == 997) // Changed comparison from 999 to 997
			q <= 0;
		else
			q <= q+1;
	
endmodule
