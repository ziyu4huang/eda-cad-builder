module top_module (
	input [255:0] in,
	input [7:0] sel,
	output  out
);

	assign out = in[sel - 1'b1]; // Modification: Select the previous bit instead of the current one

endmodule
