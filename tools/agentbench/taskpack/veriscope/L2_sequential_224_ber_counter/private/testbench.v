`timescale 1ns/1ps

module tb_ber_counter;

    reg clk, rst, expected, received, valid;
    wire [15:0] error_count;
    wire [15:0] total_count;

    ber_counter uut(.clk(clk), .rst(rst), .expected(expected), .received(received),
                     .valid(valid), .error_count(error_count), .total_count(total_count));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        // Reset
        rst = 1; valid = 0; expected = 0; received = 0;
        #20;
        rst = 0;

        // After reset, counts should be 0
        #10;
        if (error_count === 16'd0 && total_count === 16'd0) begin
            $display("[PASS] Counts are 0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: error_count=%0d, total_count=%0d", error_count, total_count);
            fail_count = fail_count + 1;
        end

        // Valid bit, matching: expected=0, received=0 -> total=1, error=0
        valid = 1; expected = 0; received = 0;
        #10;
        if (total_count === 16'd1 && error_count === 16'd0) begin
            $display("[PASS] total=1, error=0 after matching bit (0==0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] total=%0d, error=%0d, expected 1,0", total_count, error_count);
            fail_count = fail_count + 1;
        end

        // Valid bit, matching: expected=1, received=1 -> total=2, error=0
        expected = 1; received = 1;
        #10;
        if (total_count === 16'd2 && error_count === 16'd0) begin
            $display("[PASS] total=2, error=0 after matching bit (1==1)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] total=%0d, error=%0d, expected 2,0", total_count, error_count);
            fail_count = fail_count + 1;
        end

        // Valid bit, mismatch: expected=1, received=0 -> total=3, error=1
        expected = 1; received = 0;
        #10;
        if (total_count === 16'd3 && error_count === 16'd1) begin
            $display("[PASS] total=3, error=1 after mismatch (1!=0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] total=%0d, error=%0d, expected 3,1", total_count, error_count);
            fail_count = fail_count + 1;
        end

        // Valid bit, mismatch: expected=0, received=1 -> total=4, error=2
        expected = 0; received = 1;
        #10;
        if (total_count === 16'd4 && error_count === 16'd2) begin
            $display("[PASS] total=4, error=2 after mismatch (0!=1)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] total=%0d, error=%0d, expected 4,2", total_count, error_count);
            fail_count = fail_count + 1;
        end

        // Valid=0: counts should hold
        valid = 0; expected = 1; received = 0;
        #10;
        if (total_count === 16'd4 && error_count === 16'd2) begin
            $display("[PASS] Counts hold when valid=0 (total=4, error=2)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] total=%0d, error=%0d, expected 4,2 (valid=0)", total_count, error_count);
            fail_count = fail_count + 1;
        end

        // Another valid=0 cycle
        #10;
        if (total_count === 16'd4 && error_count === 16'd2) begin
            $display("[PASS] Counts still hold when valid=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] total=%0d, error=%0d, expected 4,2", total_count, error_count);
            fail_count = fail_count + 1;
        end

        // Send 4 matching bits in a row: total should go to 8, error stays 2
        valid = 1; expected = 0; received = 0;
        #10; // total=5
        expected = 1; received = 1;
        #10; // total=6
        expected = 0; received = 0;
        #10; // total=7
        expected = 1; received = 1;
        #10; // total=8
        if (total_count === 16'd8 && error_count === 16'd2) begin
            $display("[PASS] total=8, error=2 after 4 matching bits");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] total=%0d, error=%0d, expected 8,2", total_count, error_count);
            fail_count = fail_count + 1;
        end

        // Send 3 error bits: total should go to 11, error to 5
        expected = 1; received = 0;
        #10; // total=9, error=3
        expected = 0; received = 1;
        #10; // total=10, error=4
        expected = 1; received = 0;
        #10; // total=11, error=5
        if (total_count === 16'd11 && error_count === 16'd5) begin
            $display("[PASS] total=11, error=5 after 3 error bits");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] total=%0d, error=%0d, expected 11,5", total_count, error_count);
            fail_count = fail_count + 1;
        end

        // Test reset mid-operation
        rst = 1;
        #10;
        rst = 0;
        if (total_count === 16'd0 && error_count === 16'd0) begin
            $display("[PASS] Counts reset to 0 after mid-operation reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] total=%0d, error=%0d after reset", total_count, error_count);
            fail_count = fail_count + 1;
        end

        // Send 2 bits post-reset: 1 match, 1 error
        expected = 1; received = 1;
        #10; // total=1, error=0
        if (total_count === 16'd1 && error_count === 16'd0) begin
            $display("[PASS] total=1, error=0 after post-reset match");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] total=%0d, error=%0d, expected 1,0", total_count, error_count);
            fail_count = fail_count + 1;
        end

        expected = 0; received = 1;
        #10; // total=2, error=1
        if (total_count === 16'd2 && error_count === 16'd1) begin
            $display("[PASS] total=2, error=1 after post-reset error");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] total=%0d, error=%0d, expected 2,1", total_count, error_count);
            fail_count = fail_count + 1;
        end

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
