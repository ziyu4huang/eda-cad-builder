module top_module (
	input a,
	input b,
	output sum,
	output cout
);

	assign {cout, sum} = {1'b0, a+b}; // Change: Forced cout to be 0, only sum is calculated

endmodule
