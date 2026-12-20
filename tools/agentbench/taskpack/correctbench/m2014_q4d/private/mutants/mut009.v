module top_module (
	input clk,
	input in,
	output logic out
);

	initial
		out = 0;
		
	always@(posedge clk) begin
		out <= {1'b0, in} ^ out; // Added 1'b0 to 'in' before XOR, this won't compile as intended and is considered a logic error due to width mismatch
	end

endmodule
