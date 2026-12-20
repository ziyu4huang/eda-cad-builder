module top_module (
	input a,
	input b,
	input c,
	input d,
	input e,
	output [24:0] out
);

	assign out = ~{ {5{a}}, {5{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {4{a,b,c,d,e}}; // Changed {5{a,b,c,d,e}} to {4{a,b,c,d,e}}, decreasing the replication in the XOR operation by 1

endmodule
