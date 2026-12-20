module top_module (
	input [99:0] in,
	output reg [99:0] out
);
	
	always_comb
		for (int i=0;i<$bits(out);i++)
			out[i] = in[$bits(out)-i]; // Change: Removed the -1, causing index out of bounds for in[]
	
endmodule
