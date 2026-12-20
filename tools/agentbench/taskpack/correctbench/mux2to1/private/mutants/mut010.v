module top_module (
	input a,
	input b,
	input sel,
	output out
);

	// Change: Implemented using a case statement, functionally same but structurally different.
	always @(*) begin
		case(sel)
			1'b0: out = a;
			1'b1: out = b;
			default: out = 1'bx; // Added an undefined case handling even though it's unreachable with a 1-bit sel.
		endcase
	end
	
endmodule
