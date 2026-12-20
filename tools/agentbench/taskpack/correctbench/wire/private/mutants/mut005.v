module top_module(
    input in,
    output out);
    
    assign out = in ^ 1'b0; // Changed: XOR operation with 0
    
endmodule
