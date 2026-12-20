module top_module(
    input in,
    output out);
    
    assign out = in >>> 1'b0; // Changed: Arithmetic right shift by 0
    
endmodule
