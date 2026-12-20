module top_module (
	input [99:0] in,
	output [98:0] out_both,
	output [99:1] out_any,
	output [99:0] out_different
);

	assign out_both = ~in & in[99:1]; // Change: Used ~in instead of in for out_both, inverting the input bits before the AND operation.
	assign out_any = in | in[99:1];
	assign out_different = in ^ {in[0], in[99:1]};
	
endmodule
