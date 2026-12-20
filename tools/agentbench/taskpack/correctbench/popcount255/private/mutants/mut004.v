module top_module (
	input [254:0] in,
	output reg [7:0] out
);

	always_comb  begin
		out = 0;
		for (int i=1;i<255;i++) // Changed starting index of loop from i=0 to i=1, skipping the first bit
			out = out + in[i];
	end
	
endmodule
