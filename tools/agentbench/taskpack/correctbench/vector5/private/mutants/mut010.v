module top_module (
	input a,
	input b,
	input c,
	input d,
	input e,
	output [24:0] out
);

	assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}, 1'b0}; // Added a 1'b0 to the end of the vector in the XOR operation

endmodule
