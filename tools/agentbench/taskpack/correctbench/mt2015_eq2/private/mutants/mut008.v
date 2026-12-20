module top_module(
	input [1:0] A,
	input [1:0] B,
	output z);

	assign z = A[1:0]>B[1:0]; // Changed equality check to greater than
endmodule
