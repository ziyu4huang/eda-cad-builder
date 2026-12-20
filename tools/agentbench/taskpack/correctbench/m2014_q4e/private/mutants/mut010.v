module top_module (
	input in1,
	input in2,
	output logic out
);

	assign out = ~((in1 & in2) | in2); // Combined AND with in2 and OR with in2
endmodule
