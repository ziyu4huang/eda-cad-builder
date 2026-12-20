module top_module(
	input clk,
	input reset,
	output reg [3:0] q);
	
	always @(negedge clk) // Changed posedge to negedge
		if (reset)
			q <= 0;
		else
			q <= q + 1;
	
endmodule
