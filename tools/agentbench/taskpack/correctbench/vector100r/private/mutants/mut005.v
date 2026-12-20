module top_module (
	input [99:0] in,
	output reg [99:0] out
);
	
	always_comb 
		for (int i=0;i<$bits(out);i++)
			out[i] = in[$bits(out)-i-1];
			out[99] = in[0]; // Change: Explicitly set the last bit to the first bit of input, redundant but different
	
endmodule
