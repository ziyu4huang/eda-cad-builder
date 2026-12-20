module top_module (
	input [255:0] in,
	input [7:0] sel,
	output  out
);

	assign out = in[sel ^ 1'b1]; // Modification: XOR sel with 1 to slightly change selection logic

endmodule
