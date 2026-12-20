module top_module (
	input clk,
	input reset,
	input x,
	output reg z
);
	parameter A=0, B=1, C=2, D=3, E=4;
	reg [2:0] state, next;

	always @(posedge clk) begin
		if (reset) state <= A;
		else state <= next; // No change here.
	end
	
	always_comb begin
		case (state)
			A: next = x ? B : A; // No change here.
			B: next = x ? E : B; // No change here.
			C: next = x ? B : C; // No change here.
			D: next = x ? C : D; // Change: original was "D: next = x ? C : B;"
			E: next = x ? E : D; // No change here.		
			default: next = 'x;
		endcase
	end
	    
	assign z = (state == D) || (state == E); // No change here.
	
endmodule
