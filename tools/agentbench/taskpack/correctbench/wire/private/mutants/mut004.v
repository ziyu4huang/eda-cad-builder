module top_module(
    input in,
    output out);
    
    assign out = in & 1'b1; // Changed: AND operation with 1
    
endmodule
