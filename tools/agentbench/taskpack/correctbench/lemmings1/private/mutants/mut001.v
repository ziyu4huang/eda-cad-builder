module top_module (
	input clk,
	input areset,
	input bump_left,
	input bump_right,
	output walk_left,
	output walk_right
);
	parameter WL=0, WR=1;
	reg state;
	reg next;
    
    always_comb begin
		case (state)
			WL: next = bump_left ? WR : WL; // Unchanged
			WR: next = bump_right ? WR: WR; // Changed WL to WR in bump_right case
		endcase
    end
    
    always @(posedge clk, posedge areset) begin
		if (areset) state <= WL;
        else state <= next;
	end
		
	assign walk_left = (state==WL);
	assign walk_right = (state==WR);
endmodule
