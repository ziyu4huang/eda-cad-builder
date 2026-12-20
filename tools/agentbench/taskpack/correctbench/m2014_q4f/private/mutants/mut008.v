module top_module (
	input in1,
	input in2,
	output logic out
);

	assign out = in1 & (~in2 | in2); // Added OR operation with in2 and its inverse
endmodule
