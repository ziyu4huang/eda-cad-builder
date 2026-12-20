module top_module (
	input a,
	input b,
	input cin,
	output cout,
	output sum
);

	assign {cout, sum} = a - b + cin; // Changed '+' to '-' between a and b
endmodule
