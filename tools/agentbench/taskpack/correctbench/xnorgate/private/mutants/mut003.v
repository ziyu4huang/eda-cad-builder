module top_module(
	input a, 
	input b,
	output out
);
	
	assign out = ~(a|b); // Change: Replaced XOR with OR, then NOTed it.
	
endmodule
