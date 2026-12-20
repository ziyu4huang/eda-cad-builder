module top_module (
	input in1,
	input in2,
	output logic out
);

	assign out = ~(in2); // Only considering in2 for the NOR operation
endmodule
