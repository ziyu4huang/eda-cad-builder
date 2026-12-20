module top_module (
	input [15:0] in,
	output [7:0] out_hi,
	output [7:0] out_lo
);
	
	assign out_hi = in[14:7]; // Change upper byte range.
	assign out_lo = in[6:0]; // Change lower byte range, losing 1 bit.

endmodule
