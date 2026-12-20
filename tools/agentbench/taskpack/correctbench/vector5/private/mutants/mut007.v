module top_module (
	input a,
	input b,
	input c,
	input d,
	input e,
	output [24:0] out
);

	assign out = ~{ {5{a}}, {5{b}}, {4{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}}; // Changed {5{c}} to {4{c}}, decreasing the replication of 'c' by 1

endmodule
