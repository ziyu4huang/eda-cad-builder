module top_module (
	input [2:0] a, 
	output reg [15:0] q
);

	always @(*) 
		case (a)
			0: q = 4658; // No change
			1: q = 44768; // No change
			2: q = 10196; // No change
			3: q = 23054; // No change
			4: q = 8294; // No change
			5: q = 25807; // Changed 25806 to 25807
			6: q = 50470; // No change
			7: q = 12057; // No change
		endcase
	
endmodule
