module top_module (
	input [99:0] in,
	output reg [99:0] out
);
	
	always_comb 
		for (int i=0;i<$bits(out);i++) // Change: modified the loop condition to run one less iteration
			out[i] = in[$bits(out)-i-2]; // This also shifts the bit assignment by one, creating a different output
	
endmodule
