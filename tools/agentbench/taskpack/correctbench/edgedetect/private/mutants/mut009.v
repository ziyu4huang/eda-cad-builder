module top_module(
    input clk,
    input [7:0] in,
    output reg [7:0] pedge);

    reg [7:0] d_last;
    
    always @(posedge clk) begin
        d_last <= {2'b00, in[7:2]}; // Change: Inserted 2'b00 at MSB of d_last, discarding 2 MSBs of in.
        pedge <= in & ~d_last;
    end
    
endmodule
