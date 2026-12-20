module top_module(
	input a, 
	input b,
	input c,
	output out
);
	
	assign out = ~(a | b | c); // Added NOT operator at the beginning
endmodule
