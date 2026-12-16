`timescale 1ns/1ps

module tb_gray_up_counter_4;

    reg clk, rst, enable;
    wire [3:0] gray_out;

    gray_up_counter_4 uut(.clk(clk), .rst(rst), .enable(enable), .gray_out(gray_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    // Expected Gray code sequence for binary 0..15
    reg [3:0] expected_gray [0:15];
    initial begin
        expected_gray[0]  = 4'd0;
        expected_gray[1]  = 4'd1;
        expected_gray[2]  = 4'd3;
        expected_gray[3]  = 4'd2;
        expected_gray[4]  = 4'd6;
        expected_gray[5]  = 4'd7;
        expected_gray[6]  = 4'd5;
        expected_gray[7]  = 4'd4;
        expected_gray[8]  = 4'd12;
        expected_gray[9]  = 4'd13;
        expected_gray[10] = 4'd15;
        expected_gray[11] = 4'd14;
        expected_gray[12] = 4'd10;
        expected_gray[13] = 4'd11;
        expected_gray[14] = 4'd9;
        expected_gray[15] = 4'd8;
    end

    integer i;

    initial begin
        // ====== Test 1: Reset ======
        rst = 1; enable = 0;
        #20;
        rst = 0;
        #10;
        if (gray_out === 4'd0) begin
            $display("[PASS] After reset: gray_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: gray_out=%0d, expected 0", gray_out);
            fail_count = fail_count + 1;
        end

        // ====== Test 2: Count through all 16 Gray codes ======
        enable = 1;
        for (i = 1; i < 16; i = i + 1) begin
            #10;
            if (gray_out === expected_gray[i]) begin
                $display("[PASS] binary=%0d: gray_out=%0d", i, gray_out);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] binary=%0d: gray_out=%0d, expected %0d", i, gray_out, expected_gray[i]);
                fail_count = fail_count + 1;
            end
        end

        // ====== Test 3: Wrap around back to 0 ======
        #10;
        if (gray_out === 4'd0) begin
            $display("[PASS] Wrap around: gray_out=0 (binary=0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Wrap around: gray_out=%0d, expected 0", gray_out);
            fail_count = fail_count + 1;
        end

        // ====== Test 4: Enable=0 holds value ======
        // Currently at binary=0, gray=0. Count to binary=1, gray=1.
        #10; // binary=1, gray=1
        enable = 0;
        #10;
        if (gray_out === 4'd1) begin
            $display("[PASS] enable=0 holds gray_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] enable=0: gray_out=%0d, expected 1", gray_out);
            fail_count = fail_count + 1;
        end

        #10;
        if (gray_out === 4'd1) begin
            $display("[PASS] enable=0 still holds gray_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] enable=0 cycle 2: gray_out=%0d, expected 1", gray_out);
            fail_count = fail_count + 1;
        end

        // ====== Test 5: Resume counting from held value ======
        enable = 1;
        #10; // binary=2, gray=3
        if (gray_out === 4'd3) begin
            $display("[PASS] Resume counting: gray_out=3 (binary=2)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Resume counting: gray_out=%0d, expected 3", gray_out);
            fail_count = fail_count + 1;
        end

        #10; // binary=3, gray=2
        if (gray_out === 4'd2) begin
            $display("[PASS] Continue: gray_out=2 (binary=3)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Continue: gray_out=%0d, expected 2", gray_out);
            fail_count = fail_count + 1;
        end

        // ====== Test 6: Reset mid-count ======
        #10; // binary=4, gray=6
        #10; // binary=5, gray=7
        rst = 1;
        #10;
        rst = 0;
        if (gray_out === 4'd0) begin
            $display("[PASS] Reset mid-count: gray_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Reset mid-count: gray_out=%0d, expected 0", gray_out);
            fail_count = fail_count + 1;
        end

        // ====== Test 7: Count a few after mid-count reset ======
        #10; // binary=1, gray=1
        if (gray_out === 4'd1) begin
            $display("[PASS] After mid-reset: gray_out=1 (binary=1)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After mid-reset: gray_out=%0d, expected 1", gray_out);
            fail_count = fail_count + 1;
        end

        #10; // binary=2, gray=3
        if (gray_out === 4'd3) begin
            $display("[PASS] After mid-reset: gray_out=3 (binary=2)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After mid-reset: gray_out=%0d, expected 3", gray_out);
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
