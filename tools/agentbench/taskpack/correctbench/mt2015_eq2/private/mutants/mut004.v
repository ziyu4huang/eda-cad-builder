module top_module(
	input [1:0] A,
	input [1:0] B,
	output z);

	assign z = A[1:0]==B[1:0] && A[0]; // Added an extra condition that checks A[0]
endmodule
