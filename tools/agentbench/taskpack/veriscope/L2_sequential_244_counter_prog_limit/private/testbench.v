`timescale 1ns/1ps

module tb_counter_prog_limit;

    reg clk, rst, enable;
    reg [7:0] limit;
    wire [7:0] count;
    wire at_limit;

    counter_prog_limit uut(.clk(clk), .rst(rst), .enable(enable),
                            .limit(limit), .count(count), .at_limit(at_limit));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] exp_count;
        input exp_at_limit;
        input [255:0] msg;
        begin
            if (count === exp_count && at_limit === exp_at_limit) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: count=%0d (exp %0d), at_limit=%b (exp %b)",
                         msg, count, exp_count, at_limit, exp_at_limit);
                fail_count = fail_count + 1;
            end
        end
    endtask

    integer i;

    initial begin
        // ====== Reset ======
        rst = 1; enable = 0; limit = 8'd10;
        #20;
        rst = 0;
        #10;
        check(8'd0, 1'b0, "after reset: count=0");

        // ====== Test 1: Count to limit=10 ======
        enable = 1;
        for (i = 1; i <= 10; i = i + 1) begin
            #10;
            if (i < 10)
                check(i[7:0], 1'b0, "counting up");
            else
                check(8'd10, 1'b1, "count=10, at_limit=1");
        end

        // ====== Test 2: Wrap to 0 ======
        #10;
        check(8'd0, 1'b0, "wrap: count=0 after limit");

        // ====== Test 3: Count again to verify ======
        #10;
        check(8'd1, 1'b0, "count=1 after wrap");

        #10;
        check(8'd2, 1'b0, "count=2");

        // ====== Test 4: Disable enable ======
        enable = 0;
        #10;
        check(8'd2, 1'b0, "enable=0: count holds at 2, at_limit=0");

        #10;
        check(8'd2, 1'b0, "enable=0: still holds");

        // ====== Test 5: Re-enable ======
        enable = 1;
        #10;
        check(8'd3, 1'b0, "re-enabled: count=3");

        // ====== Test 6: Change limit to 5 ======
        limit = 8'd5;
        #10;
        check(8'd4, 1'b0, "limit=5: count=4");

        #10;
        check(8'd5, 1'b1, "limit=5: count=5, at_limit=1");

        #10;
        check(8'd0, 1'b0, "limit=5: wrap to 0");

        #10;
        check(8'd1, 1'b0, "limit=5: count=1");

        // ====== Test 7: Change limit below current count ======
        // count is 1, set limit to 0
        limit = 8'd0;
        #10;
        check(8'd0, 1'b1, "limit=0: count wraps to 0, at_limit=1 (count>=limit)");

        #10;
        check(8'd0, 1'b1, "limit=0: stays at 0, at_limit=1");

        // ====== Test 8: Change limit to 3 ======
        limit = 8'd3;
        #10;
        check(8'd1, 1'b0, "limit=3: count=1");

        #10;
        check(8'd2, 1'b0, "limit=3: count=2");

        #10;
        check(8'd3, 1'b1, "limit=3: count=3, at_limit=1");

        #10;
        check(8'd0, 1'b0, "limit=3: wrap to 0");

        // ====== Test 9: Reset mid-count ======
        #10;
        check(8'd1, 1'b0, "count=1");

        rst = 1;
        #10;
        rst = 0;
        check(8'd0, 1'b0, "reset mid-count: count=0");

        #10;
        check(8'd1, 1'b0, "after reset: count=1");

        #10;

        // Summary
        $display("-----------------------------");
        $display("Pass: %0d, Fail: %0d", pass_count, fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $finish;
    end

endmodule
