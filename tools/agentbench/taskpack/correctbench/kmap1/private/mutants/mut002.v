module top_module(
	input a, 
	input b,
	input c,
	output out
);
	
	assign out = (a | b & c); // Changed OR to AND between b and c
endmodule
