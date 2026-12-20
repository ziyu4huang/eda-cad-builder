module top_module(
    input in,
    output out);
    
    assign out = in | 1'b0; // Changed: OR operation with 0
    
endmodule
