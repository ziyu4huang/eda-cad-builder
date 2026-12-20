module top_module (
	input a,
	input b,
	input sel,
	output out
);

	assign out = sel ? a : b; // Change: swapped a and b in the ternary operator.
	
endmodule
