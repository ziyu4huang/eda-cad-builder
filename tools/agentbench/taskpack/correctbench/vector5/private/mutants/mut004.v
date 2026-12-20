module top_module (
	input a,
	input b,
	input c,
	input d,
	input e,
	output [24:0] out
);

	assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {4{d}}, {5{e}} } ^ {5{a,b,c,d,e}}; // Changed {5{d}} to {4{d}}, decreasing the replication of 'd' by 1

endmodule
