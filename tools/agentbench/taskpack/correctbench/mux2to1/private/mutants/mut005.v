module top_module (
	input a,
	input b,
	input sel,
	output reg out // Change: output changed from wire to reg.
);

	always @(sel or a or b) begin
		out = sel ? b : a; // Used procedural assignment inside always block.
	end
	
endmodule
