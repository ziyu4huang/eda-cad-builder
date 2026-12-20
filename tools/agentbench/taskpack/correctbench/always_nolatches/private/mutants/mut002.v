module top_module (
	input [15:0] scancode,
	output reg left,
	output reg down,
	output reg right,
	output reg up
);

	always @(*) begin
		// Change: Initially set {up, left, down, right} to 4'b0001 instead of 0
		{up, left, down, right} = 4'b0001;
		case (scancode)
			16'he06b: left = 1;
			16'he072: down = 1;
			16'he074: right = 1;
			16'he075: up = 1;
		endcase
	end
	
endmodule
