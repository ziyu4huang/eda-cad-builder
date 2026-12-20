module top_module (
	input a,
	input b,
	input c,
	input d,
	input e,
	output [24:0] out
);

	assign out = ~{ {5{a}}, {6{b}}, {5{c}}, {5{d}}, {5{e}} } ^ {5{a,b,c,d,e}}; // Changed {5{b}} to {6{b}}, increasing the replication of 'b' by 1

endmodule
