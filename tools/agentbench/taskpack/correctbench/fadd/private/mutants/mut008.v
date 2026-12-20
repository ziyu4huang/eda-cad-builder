module top_module (
	input a,
	input b,
	input cin,
	output cout,
	output sum
);

	assign {cout, sum} = a + b + cin ^ 1'b1; // Added XOR with 1 to the sum of a, b, and cin
endmodule
