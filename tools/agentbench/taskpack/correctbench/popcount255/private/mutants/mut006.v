module top_module (
	input [254:0] in,
	output reg [7:0] out
);

	always_comb  begin
		out = 0;
		for (int i=0;i<255;i++)
			out = out + (in[i] && 1'b1); // Changed addition operand to bitwise AND with 1'b1
	end
	
endmodule
