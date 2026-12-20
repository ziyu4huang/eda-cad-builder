module top_module(
    input clk,
    input [7:0] in,
    output reg [7:0] pedge);

    reg [8:0] d_last; // Change: Increased the size of d_last to 9 bits.
    
    always @(posedge clk) begin
        d_last <= {in, 1'b0}; // Added an extra 0 bit at LSB for mutation.
        pedge <= in & ~d_last[8:1]; // Adjusted to handle 9-bit d_last in comparison.
    end
    
endmodule
