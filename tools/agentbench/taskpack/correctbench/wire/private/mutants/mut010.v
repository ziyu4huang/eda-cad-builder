module top_module(
    input in,
    output out);
    
    assign out = in << 1'b0; // Changed: Logical left shift by 0
    
endmodule
