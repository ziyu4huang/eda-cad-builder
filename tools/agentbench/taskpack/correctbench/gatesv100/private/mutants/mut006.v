module top_module (
	input [99:0] in,
	output [98:0] out_both,
	output [99:1] out_any,
	output [99:0] out_different
);

	assign out_both = in & in[99:1];
	assign out_any = in | in[99:1];
	assign out_different = in ^ in; // Change: Used in ^ in for out_different, resulting in all 0s because a bit XOR with itself is always 0.
	
endmodule
