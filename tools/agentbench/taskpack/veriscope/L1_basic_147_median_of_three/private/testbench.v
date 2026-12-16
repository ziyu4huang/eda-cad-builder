`timescale 1ns/1ps

module tb_median_of_three;
    reg [7:0] a, b, c;
    wire [7:0] median;

    median_of_three uut (
        .a(a),
        .b(b),
        .c(c),
        .median(median)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] ta, tb, tc, expected;
        input integer test_num;
        begin
            a = ta; b = tb; c = tc;
            #10;
            if (median === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: a=%0d b=%0d c=%0d -> median=%0d (expected %0d)",
                         test_num, ta, tb, tc, median, expected);
            end
        end
    endtask

    initial begin
        $display("Testing median_of_three...");

        // Tests 1-6: All 6 orderings of {10, 20, 30} -- median always 20
        check(8'd10, 8'd20, 8'd30, 8'd20, 1);   // a < b < c
        check(8'd10, 8'd30, 8'd20, 8'd20, 2);   // a < c < b
        check(8'd20, 8'd10, 8'd30, 8'd20, 3);   // b < a < c
        check(8'd20, 8'd30, 8'd10, 8'd20, 4);   // c < a < b
        check(8'd30, 8'd10, 8'd20, 8'd20, 5);   // b < c < a
        check(8'd30, 8'd20, 8'd10, 8'd20, 6);   // c < b < a

        // Tests 7-9: Two equal values
        check(8'd10, 8'd10, 8'd20, 8'd10, 7);   // a == b < c
        check(8'd10, 8'd20, 8'd10, 8'd10, 8);   // a == c < b
        check(8'd20, 8'd10, 8'd10, 8'd10, 9);   // b == c < a

        // Tests 10-12: Two equal values (equal is max)
        check(8'd20, 8'd20, 8'd10, 8'd20, 10);  // a == b > c
        check(8'd20, 8'd10, 8'd20, 8'd20, 11);  // a == c > b
        check(8'd10, 8'd20, 8'd20, 8'd20, 12);  // b == c > a

        // Test 13: All equal
        check(8'd42, 8'd42, 8'd42, 8'd42, 13);

        // Test 14: Extreme values -- 0, 127, 255
        check(8'd0, 8'd127, 8'd255, 8'd127, 14);

        // Test 15: Extreme values reversed
        check(8'd255, 8'd127, 8'd0, 8'd127, 15);

        // Test 16: All zeros
        check(8'd0, 8'd0, 8'd0, 8'd0, 16);

        // Test 17: All max
        check(8'd255, 8'd255, 8'd255, 8'd255, 17);

        // Test 18: Close values
        check(8'd100, 8'd101, 8'd99, 8'd100, 18);

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);

        if (fail_count == 0) begin
            $display("TEST PASSED");
        end else begin
            $display("TEST FAILED");
        end
        $display("=================================");

        $finish;
    end
endmodule
