module top_module (
	input [254:0] in,
	output reg [7:0] out
);

	always_comb  begin
		out = 0;
		for (int i=0;i<254;i++) // Changed loop condition i<255 to i<254, reducing loop count by 1
			out = out + in[i];
	end
	
endmodule
