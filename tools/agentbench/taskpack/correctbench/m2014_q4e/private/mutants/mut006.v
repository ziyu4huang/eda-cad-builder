module top_module (
	input in1,
	input in2,
	output logic out
);

	assign out = ~((in1 | in2) | 1'b0); // Added OR with 0 before NOT operator
endmodule
