module top_module (
	input a,
	input b,
	output sum,
	output cout
);

	assign {cout, sum} = a-b; // Change: Subtraction instead of addition

endmodule
