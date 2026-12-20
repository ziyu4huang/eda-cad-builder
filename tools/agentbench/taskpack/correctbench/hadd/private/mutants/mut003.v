module top_module (
	input a,
	input b,
	output sum,
	output cout
);

	assign {cout, sum} = a|b; // Change: OR operation instead of addition

endmodule
