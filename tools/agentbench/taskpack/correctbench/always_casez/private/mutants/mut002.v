module top_module (
	input [7:0] in,
	output reg [2:0] pos
);

	always @(*) begin
		casez (in)
			default : pos = 2'h1; // Changed default case to pos = 2'h1
			8'bzzzzzzz1: pos = 3'h0; // No change
			8'bzzzzzz1z: pos = 3'h1; // No change
			8'bzzzzz1zz: pos = 3'h2; // No change
			8'bzzzz1zzz: pos = 3'h3; // No change
			8'bzzz1zzzz: pos = 3'h4; // No change
			8'bzz1zzzzz: pos = 3'h5; // No change
			8'bz1zzzzzz: pos = 3'h6; // No change
			8'b1zzzzzzz: pos = 3'h7; // No change
		endcase
	end
	
endmodule
