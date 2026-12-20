module top_module(
	input a, 
	input b,
	output out
);
	
	assign out = ~(a^b); // Change: None, this is the original for reference.
	
endmodule
