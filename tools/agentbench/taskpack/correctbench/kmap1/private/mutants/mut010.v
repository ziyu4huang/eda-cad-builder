module top_module(
	input a, 
	input b,
	input c,
	output out
);
	
	assign out = (!(a | b | c)); // Added an extra NOT operator, making it a double negative
endmodule
