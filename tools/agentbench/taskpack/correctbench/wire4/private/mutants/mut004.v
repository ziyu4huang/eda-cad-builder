module top_module (
    input a,
    input b,
    input c,
    output w,
    output x,
    output y,
    output z  );
    
    assign {x,w,y,z} = {a,b,b,c}; // Changed the output order to {x,w,y,z}
    
endmodule
