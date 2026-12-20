module top_module (
	input [7:0] in,
	output [7:0] out
);
	// Changed out[0] and out[1] positions
	assign {out[1],out[0],out[2],out[3],out[4],out[5],out[6],out[7]} = in;
	
endmodule
