module top_module (
	input [7:0] in,
	output [7:0] out
);
	// Used bitwise AND with 1 on out[0], which does not change functionality but changes the expression
	assign {out[0],out[1],out[2],out[3],out[4],out[5],out[6],out[7]} = in & 8'hFF;
	
endmodule
