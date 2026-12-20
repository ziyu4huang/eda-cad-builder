module top_module(
    input a, 
    input b,
    output out
);

    assign out = ~(a ^ b); // Changed | to ^ for XOR operation
    
endmodule
