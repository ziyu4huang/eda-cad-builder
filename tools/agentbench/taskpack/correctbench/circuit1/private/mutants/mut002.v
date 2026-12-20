module top_module (
	input a, 
	input b, 
	output q
);

	assign q = a&b; // No change, for baseline comparison
	assign q = ~q; // Added inversion of q, inverting the output
endmodule
