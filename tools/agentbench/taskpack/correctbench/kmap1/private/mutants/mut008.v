module top_module(
	input a, 
	input b,
	input c,
	output out
);
	
	assign out = (b | c); // Removed a from the equation
endmodule
