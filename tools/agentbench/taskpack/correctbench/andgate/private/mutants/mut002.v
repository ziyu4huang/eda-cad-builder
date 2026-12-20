module top_module(
    input a, 
    input b,
    output out
);
    
    assign out = a ^ b; // Changed & to ^ to create an XOR gate
    
endmodule
