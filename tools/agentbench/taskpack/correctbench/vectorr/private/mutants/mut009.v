module top_module (
	input [7:0] in,
	output [7:0] out
);
	// Swapped the positions of out[6] and out[7]
	assign {out[0],out[1],out[2],out[3],out[4],out[5],out[7],out[6]} = in;
	
endmodule
