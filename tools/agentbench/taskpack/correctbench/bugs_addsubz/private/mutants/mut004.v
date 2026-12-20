module top_module (
	input do_sub,
	input [7:0] a,
	input [7:0] b,
	output reg [7:0] out,
	output reg result_is_zero
);

	always @(*) begin
		case (do_sub)
			0: out = a + b;
			// Removed case 1 entirely, altering behavior for subtraction
		endcase
		result_is_zero = (out == 0);
	end
	
endmodule
