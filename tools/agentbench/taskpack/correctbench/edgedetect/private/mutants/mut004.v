module top_module(
    input clk,
    input [7:0] in,
    output reg [7:0] pedge);

    reg [7:0] d_last;
    
    always @(posedge clk) begin
        d_last <= in;
        pedge[7:0] <= {in[6:0], ~d_last[7]}; // Change: Modified the pedge computation to shift bits and invert the MSB of d_last.
    end
    
endmodule
