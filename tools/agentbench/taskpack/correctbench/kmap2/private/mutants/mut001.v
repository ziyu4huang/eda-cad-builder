module top_module (
	input a, 
	input b,
	input c,
	input d,
	output out
);
	
	assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&d); // Changed (~d&~a) to (~d&~b)
endmodule
