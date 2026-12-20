module top_module (
	input in1,
	input in2,
	output logic out
);

	assign out = (in1 & ~in2) == 1'b0; // Added equality check to 0
endmodule
