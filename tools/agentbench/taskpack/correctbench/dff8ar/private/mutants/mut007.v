module top_module(
	input clk,
	input [7:0] d,
	input areset,
	output reg [7:0] q);

	always @(posedge clk, posedge areset)
		if (areset)
			q <= 1; // Change: Reset value changed from 0 to 1
		else
			q <= d;
	
endmodule
