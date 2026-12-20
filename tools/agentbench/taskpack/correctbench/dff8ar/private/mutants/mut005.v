module top_module(
	input clk,
	input [6:0] d, // Change: Width of d reduced to 7 bits
	input areset,
	output reg [7:0] q);

	always @(posedge clk, posedge areset)
		if (areset)
			q <= 0;
		else
			q <= {1'b0, d}; // Adding a leading zero to keep q's width consistent
	
endmodule
