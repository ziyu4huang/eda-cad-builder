module top_module(
    output out);
    
    assign out = !(1'b1); // Used logical NOT on 1, which gives 0 but changes the implementation

endmodule
