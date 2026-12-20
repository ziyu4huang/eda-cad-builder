module tb_sequence_detector_101;
    reg clk, rst, in;
    wire detected;
    sequence_detector_101 uut(.clk(clk), .rst(rst), .in(in), .detected(detected));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass = 0, fail = 0;
    initial begin
        rst = 1; in = 0; #20; rst = 0;
        in = 1; #10; in = 0; #10; in = 1; #10;
        if (detected) pass++; else fail++;
        in = 0; #10; if (!detected) pass++; else fail++;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
