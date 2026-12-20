module top_module (
	input sel,
	input [7:0] a,
	input [7:0] b,
	output reg [7:0] out
);

    assign out = sel ? a[7:0] : b[7:0]; // Explicitly specified bit range, though no functional change
endmodule
