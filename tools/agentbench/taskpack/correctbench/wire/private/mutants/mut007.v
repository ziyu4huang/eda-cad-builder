module top_module(
    input in,
    output out);
    
    assign out = ~in; // Changed: Complement of input to output
    
endmodule
