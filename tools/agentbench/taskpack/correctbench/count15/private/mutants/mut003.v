module top_module(
	input clk,
	input reset,
	output reg [3:0] q);
	
	always @(posedge clk)
		if (reset)
			q <= 0;
		else if (q == 15) // Added condition to stop counting after reaching 15
			q <= q;
		else
			q <= q + 1;
	
endmodule
