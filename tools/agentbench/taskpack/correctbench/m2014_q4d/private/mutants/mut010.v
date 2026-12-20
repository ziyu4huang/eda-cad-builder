module top_module (
	input clk,
	input in,
	output logic out
);

	initial
		out = 0;
		
	always@(posedge clk) begin
		out[0] <= in ^ out; // Attempt to assign to a bit slice of 'out', this is a logic error since 'out' is a single bit
	end

endmodule
