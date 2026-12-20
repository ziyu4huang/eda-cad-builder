module top_module(
	input clk,
	input reset,
	output reg [3:0] q);
	
	always @(posedge clk)
		if (!reset) // Changed reset condition to negate reset
			q <= 0;
		else
			q <= q + 1;
	
endmodule
