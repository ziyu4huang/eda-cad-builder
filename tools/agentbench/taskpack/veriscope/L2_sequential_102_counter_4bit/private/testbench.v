module tb_counter_4bit;
    reg clk, rst;
    wire [3:0] count;

    counter_4bit uut(.clk(clk), .rst(rst), .count(count));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    reg [3:0] expected;

    initial begin
        // Reset
        rst = 1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;

        // Count from 1 to 0 (wrapping through 15)
        expected = 4'd1;
        repeat(16) begin
            @(posedge clk); #1;
            if (count !== expected)
                fail_count = fail_count + 1;
            pass_count = pass_count + 1;
            expected = expected + 1;
        end

        // Verify wrap around: next value should be 1
        @(posedge clk); #1;
        if (count !== 4'd1) fail_count = fail_count + 1;

        $display("Tests run: %0d", pass_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else begin
            $display("TEST FAILED: %0d errors", fail_count);
        end
        $finish;
    end
endmodule
