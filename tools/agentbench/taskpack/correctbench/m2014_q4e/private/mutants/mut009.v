module top_module (
	input in1,
	input in2,
	output logic out
);

	assign out = ~(in1 | in2 | in1); // Duplicated in1 in OR operation
endmodule
