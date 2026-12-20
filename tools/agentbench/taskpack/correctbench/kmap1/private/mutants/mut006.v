module top_module(
	input a, 
	input b,
	input c,
	output out
);
	
	assign out = (a | b); // Removed c from the equation
endmodule
