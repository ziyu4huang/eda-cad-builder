module top_module (
	input [255:0] in,
	input [7:0] sel,
	output  out
);

	assign out = in[sel | 1'b0]; // Modification: OR sel with 0 (no change in logic, but adds an operation)

endmodule
