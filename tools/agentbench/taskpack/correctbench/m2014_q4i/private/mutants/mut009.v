module top_module(
    output out);
    
    assign out = 1'b0 ? 1'b0 : 1'b1; // Introduced a conditional operation that results in 0

endmodule
