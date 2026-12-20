module top_module(
	input a, 
	input b,
	output out
);
	
	assign out = a^b; // Change: Directly XOR without NOTing it, similar to mutant 2 but restated for emphasis on direct XOR operation.
	
endmodule
