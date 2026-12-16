`timescale 1ns/1ps

module tb_triple_line_buf;

    reg clk, rst;
    reg [7:0] pixel_in;
    reg pixel_valid;
    wire [7:0] line0_out, line1_out, line2_out;
    wire window_valid;
    wire [5:0] pixel_x;

    triple_line_buf uut (
        .clk(clk),
        .rst(rst),
        .pixel_in(pixel_in),
        .pixel_valid(pixel_valid),
        .line0_out(line0_out),
        .line1_out(line1_out),
        .line2_out(line2_out),
        .window_valid(window_valid),
        .pixel_x(pixel_x)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer idx;

    task write_pixel;
        input [7:0] px;
        begin
            pixel_in = px;
            pixel_valid = 1;
            @(posedge clk); #1;
            pixel_valid = 0;
        end
    endtask

    // Write a full line of pixels (value = base + x)
    task write_line;
        input [7:0] base;
        integer x;
        begin
            for (x = 0; x < 64; x = x + 1) begin
                write_pixel(base + x[7:0]);
            end
        end
    endtask

    initial begin
        $display("Testing Triple Line Buffer...");

        rst = 1; pixel_in = 0; pixel_valid = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 1: Reset state
        test_num = test_num + 1;
        if (pixel_x === 6'd0 && window_valid === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state - pixel_x=%0d, window_valid=%b", test_num, pixel_x, window_valid);
        end

        rst = 0;
        @(posedge clk); #1;

        // Test 2: pixel_x increments with valid pixels
        write_pixel(8'hAA);
        test_num = test_num + 1;
        if (pixel_x === 6'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: pixel_x after 1 pixel = %0d, expected 1", test_num, pixel_x);
        end

        // Test 3: window_valid should be 0 (not enough lines yet)
        test_num = test_num + 1;
        if (window_valid === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: window_valid should be 0 after first pixel", test_num);
        end

        // Reset and start fresh
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Write line 0: pixels = 0x00+x
        write_line(8'h00);

        // Test 4: After line 0, pixel_x should wrap to 0
        test_num = test_num + 1;
        if (pixel_x === 6'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: pixel_x after line 0 = %0d, expected 0", test_num, pixel_x);
        end

        // Write line 1: pixels = 0x40+x
        write_line(8'h40);

        // Test 5: window_valid should still be 0 during lines 0 and 1
        // (need 2 complete lines before window is valid)
        // Actually after 2 complete lines, when we start writing line 2,
        // window_valid should be 1
        test_num = test_num + 1;
        // window_valid was checked during write_line; let's write first pixel of line 2
        write_pixel(8'h80); // First pixel of line 2

        if (window_valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: window_valid should be 1 at start of line 2", test_num);
        end

        // Test 6: Check line outputs at x=0
        // At x=0 of line 2:
        // line0 (oldest) = line 0 pixel 0 = 0x00
        // line1 (middle) = line 1 pixel 0 = 0x40
        // line2 (newest) = current pixel = 0x80
        test_num = test_num + 1;
        if (line0_out === 8'h00 && line1_out === 8'h40 && line2_out === 8'h80) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Line outputs at x=0: L0=%h(exp 00) L1=%h(exp 40) L2=%h(exp 80)",
                test_num, line0_out, line1_out, line2_out);
        end

        // Write more pixels of line 2 to check x=5
        for (idx = 1; idx < 6; idx = idx + 1) begin
            write_pixel(8'h80 + idx[7:0]);
        end

        // Test 7: Check outputs at x=5
        // line0 = line 0 pixel 5 = 0x05
        // line1 = line 1 pixel 5 = 0x45
        // line2 = line 2 pixel 5 = 0x85
        test_num = test_num + 1;
        if (line0_out === 8'h05 && line1_out === 8'h45 && line2_out === 8'h85) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Line outputs at x=5: L0=%h(exp 05) L1=%h(exp 45) L2=%h(exp 85)",
                test_num, line0_out, line1_out, line2_out);
        end

        // Complete line 2
        for (idx = 6; idx < 64; idx = idx + 1) begin
            write_pixel(8'h80 + idx[7:0]);
        end

        // Write line 3: pixels = 0xC0+x
        // Now: oldest=line1, middle=line2, newest=line3
        write_pixel(8'hC0); // x=0 of line 3

        // Test 8: After rotation
        // line0 (oldest) = line 1 pixel 0 = 0x40
        // line1 (middle) = line 2 pixel 0 = 0x80
        // line2 (newest) = line 3 pixel 0 = 0xC0
        test_num = test_num + 1;
        if (line0_out === 8'h40 && line1_out === 8'h80 && line2_out === 8'hC0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: After rotation: L0=%h(exp 40) L1=%h(exp 80) L2=%h(exp C0)",
                test_num, line0_out, line1_out, line2_out);
        end

        // Test 9: window_valid stays 1
        test_num = test_num + 1;
        if (window_valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: window_valid should stay 1", test_num);
        end

        // Test 10: pixel_valid=0 should not change state
        pixel_valid = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (pixel_x === 6'd1) begin // should still be at x=1 from last write
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: pixel_x should not change when valid=0, got %0d", test_num, pixel_x);
        end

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

    // Timeout
    initial begin
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
