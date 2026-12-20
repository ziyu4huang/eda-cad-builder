module top_module (
    input a,
    input b,
    input c,
    output w,
    output x,
    output y,
    output z  );
    
    assign {w,x,y,z} = {1'b0,b,b,c}; // Fixed 'w' to 0 instead of mapping it to 'a'
    
endmodule
