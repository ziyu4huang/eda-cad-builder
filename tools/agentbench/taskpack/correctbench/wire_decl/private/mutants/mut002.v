module top_module (
	input a,
	input b,
	input c,
	input d,
	output out,
	output out_n );

	wire w1, w2;
	assign w1 = a|b; // Changed & to | in this line for wire w1.
	assign w2 = c&d;
	assign out = w1|w2;
	assign out_n = ~out;
	
endmodule
