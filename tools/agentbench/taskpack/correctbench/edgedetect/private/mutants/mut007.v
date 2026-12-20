module top_module(
    input clk,
    input [7:0] in,
    output reg [7:0] pedge);

    reg [7:0] d_last;
    
    always @(posedge clk) begin
        d_last <= {in[6:0], 1'b0}; // Change: d_last captures in shifted left, inserting a 0 at LSB.
        pedge <= in & ~d_last;
    end
    
endmodule
