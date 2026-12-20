module top_module(
    output out);
    
    assign out = ~1'b0; // Added a bitwise NOT operator, which does not change the output logically but differs syntactically

endmodule
