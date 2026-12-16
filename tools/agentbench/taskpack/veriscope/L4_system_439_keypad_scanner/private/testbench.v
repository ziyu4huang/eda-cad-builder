`timescale 1ns/1ps

module tb_keypad_scan_4x4;

    reg clk, rst;
    reg [3:0] col_in;
    wire [3:0] row_out;
    wire [3:0] key_code;
    wire key_valid;
    wire key_pressed;

    keypad_scan_4x4 uut (
        .clk(clk), .rst(rst),
        .col_in(col_in),
        .row_out(row_out),
        .key_code(key_code),
        .key_valid(key_valid),
        .key_pressed(key_pressed)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_row_out;
        input [3:0] expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (row_out !== expected) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - row_out=%b exp=%b", test_num, desc, row_out, expected);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task check_key;
        input [3:0] exp_code;
        input exp_valid;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (key_code !== exp_code || key_valid !== exp_valid) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - code=%0d(%0d) valid=%b(%b)",
                         test_num, desc, key_code, exp_code, key_valid, exp_valid);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task check_pressed;
        input exp_pressed;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (key_pressed !== exp_pressed) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - pressed=%b(%b)",
                         test_num, desc, key_pressed, exp_pressed);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    // Run one complete scan cycle (4 rows x 4 dwell cycles = 16 clocks + 1 debounce)
    // During the scan, simulate a key at (target_row, target_col) being pressed
    // Set target_row = -1 for no key pressed
    task run_scan;
        input integer target_row;
        input integer target_col;
        integer r, d;
        begin
            for (r = 0; r < 4; r = r + 1) begin
                for (d = 0; d < 4; d = d + 1) begin
                    // Set col_in: all high (no press) unless this is the target row
                    if (r == target_row) begin
                        col_in = 4'b1111;
                        col_in[target_col] = 1'b0; // active low
                    end else begin
                        col_in = 4'b1111; // no key pressed on this row
                    end
                    @(posedge clk); #1;
                end
            end
            // Extra clock for DEBOUNCE state processing
            col_in = 4'b1111;
            @(posedge clk); #1;
        end
    endtask

    initial begin
        $display("Testing 4x4 Keypad Matrix Scanner...");

        rst = 1; col_in = 4'b1111;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Initial row_out
        check_row_out(4'b1110, "Init row 0 driven");

        // Test 2: Row advances after 4 dwell cycles
        @(posedge clk); #1; // dwell 1
        @(posedge clk); #1; // dwell 2
        @(posedge clk); #1; // dwell 3 -> sample + advance
        @(posedge clk); #1; // Now on row 1
        check_row_out(4'b1101, "Row 1 active");

        // Reset for clean test
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 3: No key pressed for one full scan, key_valid should stay 0
        run_scan(-1, 0); // no key (17 clocks including debounce)
        check_key(4'd0, 1'b0, "No key scan 1");
        check_pressed(1'b0, "Not pressed scan 1");

        // Test 4: Press key at row 0, col 0 (key code 0) for first scan -> candidate
        run_scan(0, 0);
        check_key(4'd0, 1'b0, "Key 0 first scan - no valid yet");
        check_pressed(1'b1, "Pressed after first detect");

        // Test 5: Same key for second scan -> confirmed
        run_scan(0, 0);
        check_key(4'd0, 1'b1, "Key 0 confirmed after 2 scans");

        // Test 6: key_valid clears after debounce state already passed
        // One more scan with same key; valid should pulse again
        run_scan(0, 0);
        check_key(4'd0, 1'b1, "Key 0 still confirmed on 3rd scan");

        // Test 7: Press a different key: row 2, col 3 (key code 11)
        run_scan(2, 3); // first scan - new candidate
        check_key(4'd0, 1'b0, "Key 11 first scan");
        run_scan(2, 3); // second scan -> confirmed
        check_key(4'd11, 1'b1, "Key 11 confirmed");

        // Test 8: Key release (no key pressed)
        run_scan(-1, 0);
        check_pressed(1'b0, "Key released");

        // Test 9: Press key at row 3, col 1 (key code 13)
        run_scan(3, 1);
        run_scan(3, 1);
        check_key(4'd13, 1'b1, "Key 13 confirmed");

        // Test 10: Different key on second scan resets candidate
        run_scan(1, 2); // first scan: key 6
        run_scan(1, 3); // second scan: key 7 (different!) -> no confirm
        check_key(4'd13, 1'b0, "Changed key not confirmed");
        // But now key 7 is candidate, one more scan of key 7 confirms
        run_scan(1, 3);
        check_key(4'd7, 1'b1, "Key 7 confirmed after consistent");

        // Test 11: Reset clears everything
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;
        check_key(4'd0, 1'b0, "Reset clears key");
        check_row_out(4'b1110, "Reset row_out");

        @(posedge clk); #1;

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $display("=================================");
        $finish;
    end

    initial begin
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
