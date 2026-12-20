module top_module (
	input a,
	input b,
	input c,
	input d,
	input e,
	output [24:0] out
);

	assign out[24:1] = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} }[24:1] ^ {5{a,b,c,d,e}}[24:1]; // Removed the last comparison, out[0] will not be assigned

endmodule
