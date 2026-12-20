module top_module (
	input sel,
	input [7:0] a,
	input [7:0] b,
	output reg [7:0] out
);

    assign out = sel ? {a[6:0], a[7]} : b; // Circular shift left by 1 on 'a'
endmodule
