module top_module(
    input a, 
    input b,
    output out
);

    assign out = ~(a | b) ^ b; // Added an XOR operation with 'b'
    
endmodule
