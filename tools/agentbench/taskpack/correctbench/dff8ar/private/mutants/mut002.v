module top_module(
	input clk,
	input [7:0] d,
	input areset,
	output reg [7:0] q);

	always @(posedge clk, negedge areset) // Change: Trigger on negative edge of areset instead of positive
		if (!areset)
			q <= 0;
		else
			q <= d;
	
endmodule
