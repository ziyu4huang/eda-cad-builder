module top_module(
	input a, 
	input b,
	output out_assign,
	output reg out_alwaysblock
);
	
	assign out_assign = a & b; // No change
	always @(a) out_alwaysblock = a & b; // Changed from always @(*) to always @(a)
	
endmodule
