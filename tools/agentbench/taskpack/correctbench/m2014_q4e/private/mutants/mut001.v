module top_module (
	input in1,
	input in2,
	output logic out
);

	assign out = ~(in1 | in2); // Original: assign out = ~(in1 | in2); Modification: No change to demonstrate the original for comparison.
endmodule
