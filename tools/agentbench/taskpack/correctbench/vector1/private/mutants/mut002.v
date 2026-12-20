module top_module (
	input [15:0] in,
	output [7:0] out_hi,
	output [7:0] out_lo
);
	
	assign {out_hi, out_lo} = {in[7:0], in[15:8]}; // Swapped high and low byte assignments.

endmodule
