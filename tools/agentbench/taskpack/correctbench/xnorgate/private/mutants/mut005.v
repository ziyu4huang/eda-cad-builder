module top_module(
	input a, 
	input b,
	output out
);
	
	assign out = ~(a^~b); // Change: Inverted input b before XOR, altering the gate's logic.
	
endmodule
