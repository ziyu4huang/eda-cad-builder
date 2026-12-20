module top_module (
	input [15:0] in,
	output [7:0] out_hi,
	output [7:0] out_lo
);
	
	assign out_hi = {in[14:8], 1'b0}; // Removed the LSB of the original out_hi and appended 0 at the end.
	assign out_lo = in[7:0];

endmodule
