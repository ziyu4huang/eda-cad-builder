module top_module (
	input a,
	input b,
	input sel,
	output out
);

	assign out = sel ? (b ^ 1'b0) : (a ^ 1'b0); // Change: Added redundant XOR with 0 which has no effect.
	
endmodule
