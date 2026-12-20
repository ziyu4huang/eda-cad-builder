module top_module(
	input clk,
	input [7:0] d,
	input areset,
	output reg [7:1] q); // Change: Width of q reduced to 7 bits

	always @(posedge clk, posedge areset)
		if (areset)
			q <= 0;
		else
			q <= d[7:1]; // Ignoring the LSB of d
	
endmodule
