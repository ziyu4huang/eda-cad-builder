module top_module (
	input [7:0] a,
	input [7:0] b,
	output [7:0] s,
	output overflow
);
	
	wire [8:0] sum = a+b; // No change
	assign s = {sum[6:0], 1'b0}; // Changed output to shift right with LSB as 0
	assign overflow = !(a[7]^b[7]) && (a[7] != s[7]);
	
endmodule
