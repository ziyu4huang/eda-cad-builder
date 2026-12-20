module top_module(
	input a, 
	input b,
	output out
);
	
	assign out = (a^b); // Change: Removed the NOT operation, making it an XOR instead of XNOR.
	
endmodule
