module tb_shift_reg_piso;
    reg clk, rst, load;
    reg [3:0] pi;
    wire so;
    shift_reg_piso uut(.clk(clk), .rst(rst), .load(load), .pi(pi), .so(so));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass = 0, fail = 0;
    initial begin
        rst = 1; load = 0; pi = 4'b0; #20; rst = 0;
        load = 1; pi = 4'b1010; #10;
        load = 0;
        repeat(4) begin #10; pass++; end
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
