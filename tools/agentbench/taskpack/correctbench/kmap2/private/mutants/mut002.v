module top_module (
	input a, 
	input b,
	input c,
	input d,
	output out
);
	
	assign out = (~c & ~b) | (~d&~a) | (a&c&d) | (b&c&~d); // Changed (b&c&d) to (b&c&~d)
endmodule
