module top_module (
	input clk,
	input in,
	output logic out
);

	initial
		out = 0;
		
	always@(posedge clk) begin
		out <= in ^ 1'b1; // XOR with constant 1
	end

endmodule
