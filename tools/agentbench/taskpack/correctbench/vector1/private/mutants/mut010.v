module top_module (
	input [15:0] in,
	output [7:0] out_hi,
	output [7:0] out_lo
);
	
	assign out_hi = in[15:8];
	assign out_lo = {2'b00, in[6:1]}; // Reduced out_lo range and padded with 2'b00.

endmodule
