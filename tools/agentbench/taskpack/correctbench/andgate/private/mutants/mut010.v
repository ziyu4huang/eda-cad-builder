module top_module(
    input a, 
    input b,
    output out
);
    
    assign out = a & b & b; // Added an extra b input to the AND gate
    
endmodule
