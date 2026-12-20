module top_module (
	input [255:0] in,
	input [7:0] sel,
	output  out
);

	assign out = in[sel & 255]; // Modification: AND sel with 255 (no change in logic since sel is 8 bits)

endmodule
