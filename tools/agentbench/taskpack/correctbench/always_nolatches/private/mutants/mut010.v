module top_module (
	input [15:0] scancode,
	output reg left,
	output reg down,
	output reg right,
	output reg up
);

	always @(*) begin
		{up, left, down, right} = 0;
		case (scancode)
			16'he06b: left = 1;
			// Change: Combined cases for down and right arrows
			16'he072, 16'he074: {down, right} = 2'b11;
			16'he075: up = 1;
		endcase
	end
	
endmodule
