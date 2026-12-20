module top_module(
	input clk,
	input reset,
	output reg [3:0] q);
	
	always @(posedge clk)
		if (reset)
			q <= 0;
		else
			q <= (q + 1) & 15; // Added bitwise AND to limit the maximum value
	
endmodule
