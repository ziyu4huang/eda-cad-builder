module top_module (
	input [7:0] a,
	input [7:0] b,
	output [7:0] s,
	output overflow
);
	
	wire [9:0] sum = a+b; // Changed wire [8:0] to wire [9:0]
	assign s = sum[7:0];
	assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);
	
endmodule
