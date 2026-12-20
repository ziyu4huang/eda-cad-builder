module top_module(
	input a, 
	input b,
	input c,
	output out
);
	
	assign out = (a | c); // Removed b from the equation
endmodule
