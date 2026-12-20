module top_module (
	input clk,
	input in,
	output logic out
);

	initial
		out = 0;
		
	always@(posedge clk) begin
		out <= in ^ !out; // Complemented the output in the XOR operation
	end

endmodule
