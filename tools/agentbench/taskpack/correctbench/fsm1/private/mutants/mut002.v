module top_module (
	input clk,
	input in,
	input areset,
	output out
);
	parameter A=0, B=1;
	reg state;
	reg next;
    
    always_comb begin
		case (state)
			A: next = in ? A : B; // Change: Flipped the condition to cause a minor logical change
			B: next = in ? A : B; // Also modified here for consistency
		endcase
    end
    
    always @(posedge clk, posedge areset) begin
		if (areset) state <= B;
        else state <= next;
	end
		
	assign out = (state==B);

endmodule
