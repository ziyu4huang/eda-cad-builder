module top_module(
	input [2:0] a, 
	input [2:0] b, 
	output [2:0] out_or_bitwise,
	output out_or_logical,
	output [5:0] out_not
);
	assign out_or_bitwise = a | b;
	assign out_or_logical = a || b;
	// Change: Only taking inverse of b and ignoring a
	assign out_not = {~b, 3'b000}; // Change here
	
endmodule
