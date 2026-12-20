module top_module(
	input a, 
	input b,
	output out
);
	
	assign out = ~(a&b); // Change: Replaced XOR with AND, then NOTed it.
	
endmodule
