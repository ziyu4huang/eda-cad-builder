module top_module (
	input [7:0] in,
	output [7:0] out
);
	// Changed connection for out[7] to be from in[0] directly
	assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = {in[7:1], in[0]};
	
endmodule
