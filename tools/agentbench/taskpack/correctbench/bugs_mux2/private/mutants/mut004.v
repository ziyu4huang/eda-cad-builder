module top_module (
	input sel,
	input [7:0] a,
	input [7:0] b,
	output reg [7:0] out
);

    assign out = sel ? a : b ^ 8'hFF; // Added bitwise NOT to b
endmodule
