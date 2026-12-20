module top_module (
	input a,
	input b,
	output sum,
	output cout
);

	assign {cout, sum} = (a+b) << 1; // Change: Left shift the result by 1

endmodule
