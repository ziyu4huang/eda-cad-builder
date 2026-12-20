module top_module (
	input [254:0] in,
	output reg [7:0] out
);

	always_comb  begin
		out = 0;
		for (int i=0;i<255;i+=2) // Changed increment of i from i++ to i+=2, skipping every other bit
			out = out + in[i];
	end
	
endmodule
