`timescale 1ns/1ps

module tb_max_of_four;
    reg [7:0] a, b, c, d;
    wire [7:0] max_val;

    // Instantiate the module under test
    max_of_four uut (
        .a(a),
        .b(b),
        .c(c),
        .d(d),
        .max_val(max_val)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing max_of_four...");

        // Test 1: All equal
        a = 8'd100; b = 8'd100; c = 8'd100; d = 8'd100; #10;
        if (max_val === 8'd100) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 1: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 100)", a, b, c, d, max_val);
        end

        // Test 2: a is max
        a = 8'd200; b = 8'd50; c = 8'd100; d = 8'd150; #10;
        if (max_val === 8'd200) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 2: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 200)", a, b, c, d, max_val);
        end

        // Test 3: b is max
        a = 8'd10; b = 8'd250; c = 8'd30; d = 8'd40; #10;
        if (max_val === 8'd250) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 3: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 250)", a, b, c, d, max_val);
        end

        // Test 4: c is max
        a = 8'd5; b = 8'd15; c = 8'd255; d = 8'd25; #10;
        if (max_val === 8'd255) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 4: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 255)", a, b, c, d, max_val);
        end

        // Test 5: d is max
        a = 8'd60; b = 8'd70; c = 8'd80; d = 8'd240; #10;
        if (max_val === 8'd240) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 5: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 240)", a, b, c, d, max_val);
        end

        // Test 6: All zeros
        a = 8'd0; b = 8'd0; c = 8'd0; d = 8'd0; #10;
        if (max_val === 8'd0) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 6: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 0)", a, b, c, d, max_val);
        end

        // Test 7: All 255
        a = 8'd255; b = 8'd255; c = 8'd255; d = 8'd255; #10;
        if (max_val === 8'd255) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 7: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 255)", a, b, c, d, max_val);
        end

        // Test 8: Close values, a wins
        a = 8'd103; b = 8'd102; c = 8'd101; d = 8'd100; #10;
        if (max_val === 8'd103) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 8: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 103)", a, b, c, d, max_val);
        end

        // Test 9: Close values, d wins
        a = 8'd50; b = 8'd51; c = 8'd52; d = 8'd53; #10;
        if (max_val === 8'd53) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 9: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 53)", a, b, c, d, max_val);
        end

        // Test 10: One is 0, rest are large
        a = 8'd0; b = 8'd200; c = 8'd180; d = 8'd190; #10;
        if (max_val === 8'd200) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 10: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 200)", a, b, c, d, max_val);
        end

        // Test 11: One is 255, rest are 0
        a = 8'd0; b = 8'd0; c = 8'd0; d = 8'd255; #10;
        if (max_val === 8'd255) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 11: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 255)", a, b, c, d, max_val);
        end

        // Test 12: Two tied for max (a and c)
        a = 8'd180; b = 8'd90; c = 8'd180; d = 8'd170; #10;
        if (max_val === 8'd180) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 12: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 180)", a, b, c, d, max_val);
        end

        // Test 13: Random values set 1
        a = 8'd37; b = 8'd142; c = 8'd89; d = 8'd211; #10;
        if (max_val === 8'd211) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 13: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 211)", a, b, c, d, max_val);
        end

        // Test 14: Random values set 2
        a = 8'd220; b = 8'd15; c = 8'd198; d = 8'd73; #10;
        if (max_val === 8'd220) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 14: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 220)", a, b, c, d, max_val);
        end

        // Test 15: One value is 1, others 0
        a = 8'd0; b = 8'd1; c = 8'd0; d = 8'd0; #10;
        if (max_val === 8'd1) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 15: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 1)", a, b, c, d, max_val);
        end

        // Test 16: Three tied for max
        a = 8'd99; b = 8'd99; c = 8'd99; d = 8'd50; #10;
        if (max_val === 8'd99) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 16: a=%0d b=%0d c=%0d d=%0d max_val=%0d", a, b, c, d, max_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: a=%0d b=%0d c=%0d d=%0d max_val=%0d (expected 99)", a, b, c, d, max_val);
        end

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
