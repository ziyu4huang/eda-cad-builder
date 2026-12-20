module top_module (
	input a, 
	input b, 
	output q
);

	assign q = a&~b; // Added inversion to b
endmodule
