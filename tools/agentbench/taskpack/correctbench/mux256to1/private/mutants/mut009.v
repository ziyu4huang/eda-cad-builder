module top_module (
	input [255:0] in,
	input [7:0] sel,
	output  out
);

	assign out = (in[sel] == 1'b1) ? 1'b0 : 1'b1; // Modification: Output the opposite value of the selected input

endmodule
