module top_module(
	input a, 
	input b,
	input c,
	output out
);
	
	assign out = (a ^ b | c); // Changed OR between a and b to XOR
endmodule
