module top_module (
	input [99:0] in,
	output reg [99:0] out
);
	
	// Change: Added a temporary variable to add an unnecessary step
	reg temp;
	always_comb 
		for (int i=0;i<$bits(out);i++) {
			temp = in[$bits(out)-i-1];
			out[i] = temp;
		}
	
endmodule
