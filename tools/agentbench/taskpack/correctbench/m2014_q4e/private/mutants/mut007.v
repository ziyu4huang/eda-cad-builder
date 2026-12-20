module top_module (
	input in1,
	input in2,
	output logic out
);

	assign out = ~(in1); // Only considering in1 for the NOR operation
endmodule
