module top_module(
    input clk,
    input [7:0] in,
    output reg [7:0] pedge);

    reg [7:0] d_last;
    
    always @(posedge clk) begin
        d_last[7:0] <= {in[7:1], in[0]}; // Change: Shifted d_last assignment, keeping LSB of in as LSB of d_last.
        pedge <= in & ~d_last;
    end
    
endmodule
