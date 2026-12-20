module top_module(
    input a, 
    input b,
    output out
);
    
    assign out = ~a & b; // Inverted input a
    
endmodule
