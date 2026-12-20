module top_module (
	input [99:0] in,
	output reg [99:0] out
);
	
	always_comb 
		for (int i=0;i<$bits(out);i+=2) // Change: Increment i by 2, skipping every other bit
			out[i] = in[$bits(out)-i-1];
	
endmodule
