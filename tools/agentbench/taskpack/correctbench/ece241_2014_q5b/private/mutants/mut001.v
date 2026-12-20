module top_module (
	input clk,
	input areset,
	input x,
	output z
);

	parameter A=0,B=1;
	reg state;
	always @(posedge clk, posedge areset) begin
		if (areset)
			state <= A;
		else begin
			case (state)
				A: state <= x ? B : A; // No change here
				B: state <= B; // No change here
			endcase
		end
	end
	
	assign z = (state == A && x==1) | (state == B && x==1); // Changed x==0 to x==1 in B state output condition
endmodule
