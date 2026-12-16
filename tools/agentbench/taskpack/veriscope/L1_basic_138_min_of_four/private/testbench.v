`timescale 1ns/1ps

module tb_min_of_four;
    reg [7:0] a, b, c, d;
    wire [7:0] min_val;

    // Instantiate the module under test
    min_of_four uut (
        .a(a),
        .b(b),
        .c(c),
        .d(d),
        .min_val(min_val)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing min_of_four...");

        // Test 1: All equal
        a = 8'd75; b = 8'd75; c = 8'd75; d = 8'd75; #10;
        if (min_val === 8'd75) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 1: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 75)", a, b, c, d, min_val);
        end

        // Test 2: a is min
        a = 8'd3; b = 8'd50; c = 8'd100; d = 8'd200; #10;
        if (min_val === 8'd3) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 2: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 3)", a, b, c, d, min_val);
        end

        // Test 3: b is min
        a = 8'd120; b = 8'd7; c = 8'd200; d = 8'd150; #10;
        if (min_val === 8'd7) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 3: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 7)", a, b, c, d, min_val);
        end

        // Test 4: c is min
        a = 8'd80; b = 8'd90; c = 8'd2; d = 8'd70; #10;
        if (min_val === 8'd2) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 4: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 2)", a, b, c, d, min_val);
        end

        // Test 5: d is min
        a = 8'd200; b = 8'd180; c = 8'd160; d = 8'd1; #10;
        if (min_val === 8'd1) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 5: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 1)", a, b, c, d, min_val);
        end

        // Test 6: All zeros
        a = 8'd0; b = 8'd0; c = 8'd0; d = 8'd0; #10;
        if (min_val === 8'd0) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 6: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 0)", a, b, c, d, min_val);
        end

        // Test 7: All 255
        a = 8'd255; b = 8'd255; c = 8'd255; d = 8'd255; #10;
        if (min_val === 8'd255) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 7: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 255)", a, b, c, d, min_val);
        end

        // Test 8: One is 0, rest are 255
        a = 8'd255; b = 8'd255; c = 8'd0; d = 8'd255; #10;
        if (min_val === 8'd0) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 8: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 0)", a, b, c, d, min_val);
        end

        // Test 9: Close values, d wins
        a = 8'd44; b = 8'd43; c = 8'd42; d = 8'd41; #10;
        if (min_val === 8'd41) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 9: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 41)", a, b, c, d, min_val);
        end

        // Test 10: Close values, a wins
        a = 8'd10; b = 8'd11; c = 8'd12; d = 8'd13; #10;
        if (min_val === 8'd10) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 10: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 10)", a, b, c, d, min_val);
        end

        // Test 11: Two tied for min (b and d)
        a = 8'd130; b = 8'd25; c = 8'd90; d = 8'd25; #10;
        if (min_val === 8'd25) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 11: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 25)", a, b, c, d, min_val);
        end

        // Test 12: Random values set 1
        a = 8'd145; b = 8'd67; c = 8'd233; d = 8'd19; #10;
        if (min_val === 8'd19) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 12: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 19)", a, b, c, d, min_val);
        end

        // Test 13: Random values set 2
        a = 8'd88; b = 8'd201; c = 8'd44; d = 8'd176; #10;
        if (min_val === 8'd44) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 13: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 44)", a, b, c, d, min_val);
        end

        // Test 14: Three tied for min
        a = 8'd30; b = 8'd30; c = 8'd30; d = 8'd200; #10;
        if (min_val === 8'd30) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 14: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 30)", a, b, c, d, min_val);
        end

        // Test 15: Min is 0 at position a
        a = 8'd0; b = 8'd128; c = 8'd64; d = 8'd32; #10;
        if (min_val === 8'd0) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 15: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 0)", a, b, c, d, min_val);
        end

        // Test 16: Descending order
        a = 8'd254; b = 8'd253; c = 8'd252; d = 8'd251; #10;
        if (min_val === 8'd251) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 16: a=%0d b=%0d c=%0d d=%0d min_val=%0d", a, b, c, d, min_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: a=%0d b=%0d c=%0d d=%0d min_val=%0d (expected 251)", a, b, c, d, min_val);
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
