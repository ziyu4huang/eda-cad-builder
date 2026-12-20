module top_module(
    input clk,
    input [7:0] in,
    output reg [7:0] pedge);

    reg [7:0] d_last;
    
    always @(posedge clk) begin
        d_last <= {1'b0, in[7:1]}; // Change: d_last captures in shifted right, inserting a 0 at MSB.
        pedge <= in & ~d_last;
    end
    
endmodule
