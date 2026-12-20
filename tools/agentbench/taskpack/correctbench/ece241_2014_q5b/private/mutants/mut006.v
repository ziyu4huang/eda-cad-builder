module top_module (
	input clk,
	input areset,
	input x,
	output z
);

	parameter A=0,B=1;
	reg state;
	// Changed sensitivity list to negedge clk
	always @(negedge clk, posedge areset) begin // Changed posedge clk to negedge clk
		if (areset)
			state <= A;
		else begin
			case (state)
				A: state <= x ? B : A;
				B: state <= B;
			endcase
		end
	end
	
	assign z = (state == A && x==1) | (state == B && x==0);
endmodule
