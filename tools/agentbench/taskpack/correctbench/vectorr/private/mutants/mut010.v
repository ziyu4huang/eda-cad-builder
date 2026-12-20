module top_module (
	input [7:0] in,
	output [7:0] out
);
	// Changed out[4] to be always 0, altering functionality slightly
	assign {out[0],out[1],out[2],out[3],1'b0,out[5],out[6],out[7]} = in;
	
endmodule
