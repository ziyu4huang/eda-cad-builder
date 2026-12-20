module top_module (
	input a,
	input b,
	output sum,
	output cout
);

	assign {cout, sum} = a&b; // Change: AND operation instead of addition

endmodule
