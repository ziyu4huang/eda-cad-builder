module top_module(
	input a, 
	input b,
	output out_assign,
	output reg out_alwaysblock
);
	
	assign out_assign = a & b; // No change
	always @(*) out_alwaysblock = ~a & b; // Added NOT operation to a
	
endmodule
