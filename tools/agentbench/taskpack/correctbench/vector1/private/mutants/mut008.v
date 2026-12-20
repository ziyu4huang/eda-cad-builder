module top_module (
	input [15:0] in,
	output [7:0] out_hi,
	output [7:0] out_lo
);
	
	assign out_hi = {1'b0, in[15:9]}; // Removed the MSB of out_hi and replaced with 0.
	assign out_lo = in[7:0];

endmodule
