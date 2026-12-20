module top_module (
	input [4:1] x,
	output logic f
);

	always_comb begin
		case (x) 
			4'h0: f = 1'bx; // No change
			4'h1: f = 0; // Changed from 1'bx to 0
			4'h2: f = 0; // No change
			4'h3: f = 1'bx; // No change
			4'h4: f = 0; // Changed from 1 to 0
			4'h5: f = 1'bx; // No change
			4'h6: f = 1; // No change
			4'h7: f = 0; // No change
			4'h8: f = 0; // No change
			4'h9: f = 0; // No change
			4'ha: f = 1'bx; // No change
			4'hb: f = 1; // No change
			4'hc: f = 1; // No change
			4'hd: f = 1'bx; // No change
			4'he: f = 1; // No change
			4'hf: f = 1'bx; // No change
		endcase
	end

endmodule
