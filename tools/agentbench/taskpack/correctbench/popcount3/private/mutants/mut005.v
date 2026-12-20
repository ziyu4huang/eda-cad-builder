module top_module (
    input [2:0] in,
    output reg [1:0] out // Changed output to reg and used always block
);

    always @(in) begin
        out = in[0] + in[1] + in[2];
    end
endmodule
