module top_module (
	input in1,
	input in2,
	output logic out
);

	assign out = ~((in1 | in2) & 1'b1); // Added AND with 1 before NOT operator
endmodule
