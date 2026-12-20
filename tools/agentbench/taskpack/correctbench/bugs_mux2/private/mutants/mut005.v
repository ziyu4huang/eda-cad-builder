module top_module (
	input sel,
	input [7:0] a,
	input [7:0] b,
	output reg [7:0] out
);

    assign out = sel ? a & 8'hFF : b; // Added bitwise AND with FF to a
endmodule
