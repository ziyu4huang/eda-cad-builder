module top_module(
	input clk,
	input [7:0] d,
	input areset,
	output reg [7:0] q);

	always @(posedge clk, posedge areset)
		if (areset)
			q <= 8'hFF; // Change: Reset value changed from 0 to 255 (0xFF)
		else
			q <= d;
	
endmodule
