module top_module (
	input clk,
	input [7:0] in,
	input reset,
	output done
);
	parameter BYTE1=0, BYTE2=1, BYTE3=2, DONE=3; // No change
	reg [1:0] state;
	reg [1:0] next;
    
    wire in3 = in[3]; // No change
    
    always_comb begin
		case (state)
			BYTE1: next = in3 ? BYTE2 : BYTE2; // Mutant: changed second BYTE1 to BYTE2
			BYTE2: next = BYTE1; // Mutant: changed next = BYTE3 to BYTE1
			BYTE3: next = DONE; // No change
			DONE: next = in3 ? BYTE2 : BYTE1; // No change
		endcase
    end
    
    always @(posedge clk) begin
		if (reset) state <= BYTE1;
        else state <= next;
	end
		
	assign done = (state==DONE); // No change
endmodule
