module top_module(
    input in,
    output reg out); // Changed: Output from wire to reg
    
    always @(in) begin
        out = in;
    end
    
endmodule
