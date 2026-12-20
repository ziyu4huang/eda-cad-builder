module top_module (
	input in1,
	input in2,
	input in3,
	output logic out
);

	assign out = (~(in1 ^ in2)) ^ (in3 & in3); // Changed in3 to (in3 & in3)
endmodule
