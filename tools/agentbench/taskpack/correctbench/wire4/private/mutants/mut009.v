module top_module (
    input a,
    input b,
    input c,
    output w,
    output x,
    output y,
    output z  );
    
    assign {w,x,y,z} = {a,{1'b1},b,c}; // Inserted constant '1' before 'b', this will cause a syntax error, demonstrating a mutation that introduces a bug.
    
endmodule
