module top_module (
	input clk,
	input in,
	output logic out
);

	initial
		out = 0;
		
	always@(negedge clk) begin // Changed posedge to negedge
		out <= in ^ out;
	end

endmodule
