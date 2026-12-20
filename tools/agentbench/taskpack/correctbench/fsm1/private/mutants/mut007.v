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
			A: next = in ? B : A; // Change: Flipped the output state for condition A
			B: next = in ? B : A;
		endcase
    end
    
    always @(posedge clk, posedge areset) begin
		if (areset) state <= B;
        else state <= next;
	end
		
	assign out = (state==B);

endmodule
