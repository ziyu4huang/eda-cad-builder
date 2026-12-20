module top_module(
	input [1:0] A,
	input [1:0] B,
	output reg z); // Changed output type to reg

	always @(A or B) begin
		z = A == B; // Using procedural assignment inside always block
	end
endmodule
