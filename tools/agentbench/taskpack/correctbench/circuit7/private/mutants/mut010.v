module top_module (
	input clk,
	input a, 
	output reg q
);

	always @(posedge clk)
		q <= ~a ? 1'b0 : 1'b1; // Changed "~a" to a ternary operation, which is essentially an inversion and then selecting based on the inversion, reversed logic.

endmodule
