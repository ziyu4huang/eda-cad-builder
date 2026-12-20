module top_module (
	input in1,
	input in2,
	output logic out
);

	assign out = in1 & ~in2 & in1; // Added an extra in1 at the end, redundant logic
endmodule
