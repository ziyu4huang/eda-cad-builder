module top_module (
	input clk,
	input in,
	output logic out
);

	// Removed the initial block entirely
	always@(posedge clk) begin
		out <= in ^ out;
	end

endmodule
