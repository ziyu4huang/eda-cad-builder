module top_module (
	input in1,
	input in2,
	output logic out
);

	assign out = ~(in1 | in2) ^ 1'b1; // Added XOR with 1 after original operation
endmodule
