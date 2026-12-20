module top_module (
	input clk,
	input a, 
	output reg q
);

	always @(posedge clk)
		q <= ~a; // No change in functionality, just a comment added.

endmodule
