module top_module (
	input a,
	input b,
	output sum,
	output cout
);

	assign {cout, sum} = a^b; // Change: XOR operation instead of addition

endmodule
