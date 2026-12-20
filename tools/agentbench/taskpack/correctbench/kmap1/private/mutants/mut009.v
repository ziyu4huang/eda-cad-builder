module top_module(
	input a, 
	input b,
	input c,
	output out
);
	
	assign out = ((a | b) & c); // Changed OR to AND after (a | b)
endmodule
