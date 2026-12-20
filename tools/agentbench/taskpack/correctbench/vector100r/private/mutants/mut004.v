module top_module (
	input [99:0] in,
	output reg [99:0] out
);
	
	always_comb 
		for (int i=0;i<$bits(out)-1;i++) // Change: Stop the loop one iteration early
			out[i] = in[$bits(out)-i-1];
	
endmodule
