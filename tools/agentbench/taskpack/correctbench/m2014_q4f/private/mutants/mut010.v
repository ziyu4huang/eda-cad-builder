module top_module (
	input in1,
	input in2,
	output logic out
);

	assign out = (in1 | ~in2) & in1; // Changed initial AND to OR, then AND with in1
endmodule
