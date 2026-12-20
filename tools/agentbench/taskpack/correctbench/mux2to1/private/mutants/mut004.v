module top_module (
	input a,
	input b,
	input sel,
	output out
);

	assign out = sel && b || !sel && a; // Change: converted ternary operation to logical operation.
	
endmodule
