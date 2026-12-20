module top_module (
	input a,
	input b,
	output sum,
	output cout
);

	// Change: Added an inverter to the sum output
	assign {cout, sum} = ~(a+b);

endmodule
