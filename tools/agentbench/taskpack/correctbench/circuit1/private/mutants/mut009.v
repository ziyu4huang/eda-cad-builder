module top_module (
	input a, 
	input b, 
	output q
);

	assign q = (a^~b); // Changed & to ^ and inverted b, making it a negative XOR
endmodule
