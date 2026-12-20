module top_module (
	input a,
	input b,
	input c,
	input d,
	output out,
	output out_n );

	wire w1, w2;
	assign w1 = a&b;
	assign w2 = c&d;
	assign out = w1&w2; // Changed | to & in this line for output out.
	assign out_n = ~out;
	
endmodule
