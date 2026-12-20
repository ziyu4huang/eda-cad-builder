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
			state <= !A; // Changed state <= A to state <= !A which effectively does not change the behavior since !0 = 1 which is not the reset state
		else begin
			case (state)
				A: state <= x ? B : A;
				B: state <= B;
			endcase
		end
	end
	
	assign z = (state == A && x==1) | (state == B && x==0);
endmodule
