module top_module (
	input a,
	input b,
	input c,
	input d,
	input e,
	output [24:0] out
);

	assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {4{e}} } ^ {5{a,b,c,d,e}}; // Changed {5{e}} to {4{e}}, decreasing the replication of 'e' by 1

endmodule
