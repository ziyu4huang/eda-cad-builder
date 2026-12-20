module top_module (
	input [255:0] in,
	input [7:0] sel,
	output  out
);

	assign out = in[sel] & 1'b1; // Modification: AND the output with 1 (logically same but adds an operation)

endmodule
