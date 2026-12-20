module top_module (
	input clk,
	input in,
	output logic out
);

	initial
		out = 1; // Changed initial value of out from 0 to 1

	always@(posedge clk) begin
		out <= in ^ out;
	end

endmodule
