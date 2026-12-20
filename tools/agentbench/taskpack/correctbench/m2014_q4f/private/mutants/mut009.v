module top_module (
	input in1,
	input in2,
	output logic out
);

	assign out = (in1 & ~in2) != 1'b1; // Added inequality check to 1
endmodule
