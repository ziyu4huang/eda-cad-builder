module top_module (
	input sel,
	input [7:0] a,
	input [7:0] b,
	output reg [7:0] out
);

    assign out = sel ? a : {b[3:0], b[7:4]}; // Swapped nibbles of 'b'
endmodule
