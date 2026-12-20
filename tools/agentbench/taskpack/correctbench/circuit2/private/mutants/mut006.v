module top_module (
	input a, 
	input b, 
	input c, 
	input d,
	output q
);

	assign q = ~a^b|c^d; // Changed XOR of b and c to OR
endmodule
