module top_module (
	input sel,
	input [7:0] a,
	input [7:0] b,
	output reg [7:0] out
);

    assign out = sel ? {a[3:0], a[7:4]} : b; // Swapped nibbles of 'a'
endmodule
