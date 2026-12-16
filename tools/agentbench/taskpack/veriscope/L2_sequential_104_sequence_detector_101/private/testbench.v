module tb_sequence_detector_101;
    reg clk, rst, in;
    wire detected;

    sequence_detector_101 uut(.clk(clk), .rst(rst), .in(in), .detected(detected));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        rst = 1; in = 0; #20; rst = 0;

        // Test sequence: 1 0 1 (should detect)
        in = 1; #10; in = 0; #10; in = 1; #10;
        if (detected) pass_count++; else fail_count++;

        // Continue: 0 (no detect)
        in = 0; #10;
        if (!detected) pass_count++; else fail_count++;

        // Test: 1 0 1 again
        in = 1; #10; in = 0; #10; in = 1; #10;
        if (detected) pass_count++; else fail_count++;

        $display("PASS: %0d, FAIL: %0d", pass_count, fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $finish;
    end
endmodule
