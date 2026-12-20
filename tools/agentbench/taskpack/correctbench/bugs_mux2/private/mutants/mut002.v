module top_module (
	input sel,
	input [7:0] a,
	input [7:0] b,
	output reg [7:0] out
);

    assign out = sel ? a : b; // No change in logic; changed 'assign' to 'always @(sel or a or b)'
    always @(sel or a or b) begin
        out = sel ? a : b;
    end
endmodule
