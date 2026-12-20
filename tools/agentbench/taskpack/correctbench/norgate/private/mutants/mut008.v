module top_module(
    input a, 
    input b,
    output out
);

    assign out = ~((a | b) & b); // Changed the NOR operation to include an AND with 'b'
    
endmodule
