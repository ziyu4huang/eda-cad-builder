module top_module(
    input a, 
    input b,
    output reg out // Changed output type to reg
);
    
    always @(a or b) begin
        out = ~(a | b); // Changed assign to always block
    end
    
endmodule
