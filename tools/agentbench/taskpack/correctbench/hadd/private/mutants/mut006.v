module top_module (
	input a,
	input b,
	output sum,
	output cout
);

	assign cout = a+b; // Change: Only assign cout, remove sum assignment
	assign sum = a^b; // Additional: Exclusive OR for sum

endmodule
