module top_module (
	input [254:0] in,
	output reg [7:0] out
);

	always_comb  begin
		out = 0;
		for (int i=255;i>0;i--) // Changed loop to count backwards, which logically will produce the same result but is a minor modification
			out = out + in[i-1];
	end
	
endmodule
