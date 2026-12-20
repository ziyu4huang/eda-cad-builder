module top_module (
	input [15:0] in,
	output [7:0] out_hi,
	output [7:0] out_lo
);
	
	assign out_hi = in[15:8] | 8'h00; // Logical OR with 0x00, no functional change but adds redundancy.
	assign out_lo = in[7:0];

endmodule
