module top_module (
	input a,
	input b,
	output sum,
	output cout
);

	// Change: Swapped the order of cout and sum in the concatenation
	assign {sum, cout} = a+b; 

endmodule
