module top_module(
    input clk,
    input [7:0] in,
    output reg [7:0] pedge);

    reg [7:1] d_last; // Change: Reduced the size of d_last to 7 bits.
    
    always @(posedge clk) begin
        d_last <= in[7:1];
        pedge <= {in[7:1], 1'b0} & ~{d_last, 1'b0}; // Adjusted pedge calculation for 7-bit d_last.
    end
    
endmodule
