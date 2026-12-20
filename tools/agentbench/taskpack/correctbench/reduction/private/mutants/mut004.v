module top_module (
	input [7:0] in,
	output reg parity // Changed: Changed output from wire to reg
);

	always @(*) begin
		parity = ^in;
	end

endmodule
