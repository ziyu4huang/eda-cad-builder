module top_module (
	input [7:0] a,
	input [7:0] b,
	output [7:0] s,
	output overflow
);
	
	wire [8:0] sum = a+b; // No change
	assign s = sum[8:1]; // Changed from sum[7:0] to sum[8:1]
	assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);
	
endmodule
