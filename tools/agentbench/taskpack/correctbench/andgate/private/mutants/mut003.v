module top_module(
    input a, 
    input b,
    output out
);
    
    assign out = ~(a & b); // Added ~ operator to invert the AND gate result
    
endmodule
