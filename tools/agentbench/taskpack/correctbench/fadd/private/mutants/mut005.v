module top_module (
	input a,
	input b,
	input cin,
	output cout,
	output sum
);

	assign {cout, sum} = {1'b0, a + b + cin}; // Added a constant bit '0' at the beginning of the result
endmodule
