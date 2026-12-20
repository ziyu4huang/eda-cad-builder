module top_module(
	input a, 
	input b,
	output out_assign,
	output reg out_alwaysblock
);
	
	assign out_assign = ~a & b; // Added NOT operation to a
	always @(*) out_alwaysblock = a & b; // No change
	
endmodule
