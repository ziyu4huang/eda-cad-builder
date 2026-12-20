module top_module (
	input a,
	input b,
	input cin,
	output cout,
	output sum
);

	assign {cout, sum} = (a + b + cin) | 1'b1; // Added OR with 1 to the result
endmodule
