module top_module(
    input in,
    output out);
    
    assign out = !in; // Changed: Negated input to output
    
endmodule
