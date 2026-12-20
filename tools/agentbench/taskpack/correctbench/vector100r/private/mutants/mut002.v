module top_module (
	input [99:0] in,
	output reg [99:0] out
);
	
	always_comb 
		for (int i=1;i<=$bits(out);i++) // Change: starting the loop from 1 instead of 0
			out[i-1] = in[$bits(out)-i]; // Adjusted indexing to accommodate loop change
	
endmodule
