module top_module (
	input in1,
	input in2,
	output logic out
);

	assign out = ~in1 & ~in2; // Changed in1 to ~in1, inverting it
endmodule
