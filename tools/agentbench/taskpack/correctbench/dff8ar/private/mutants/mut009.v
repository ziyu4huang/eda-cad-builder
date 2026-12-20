module top_module(
	input clk,
	input [7:0] d,
	input areset,
	output reg [7:0] q);

	always @(posedge clk, posedge areset)
		if (areset)
			q <= 0;
		else
			q <= {d[6:0], d[7]}; // Change: Circular rotate right by 1
	
endmodule
