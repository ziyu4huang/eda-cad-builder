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
			1: out = a - b >> 1; // Changed: Shifted the subtraction result to the right by 1
		endcase
		result_is_zero = (out == 0);
	end
	
endmodule
