`timescale 1ns/1ps

module tb_cond_negate_8;
    reg [7:0] in_val;
    reg negate;
    wire [7:0] out_val;

    // Instantiate the module under test
    cond_negate_8 uut (
        .in_val(in_val),
        .negate(negate),
        .out_val(out_val)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing cond_negate_8...");

        // Test 1: negate=0, in_val=0 -> 0 (pass-through zero)
        in_val = 8'd0; negate = 1'b0; #10;
        if (out_val === 8'd0) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 1: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: in_val=%0d negate=%b out_val=%0d (expected 0)", in_val, negate, out_val);
        end

        // Test 2: negate=0, in_val=1 -> 1 (pass-through one)
        in_val = 8'd1; negate = 1'b0; #10;
        if (out_val === 8'd1) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 2: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: in_val=%0d negate=%b out_val=%0d (expected 1)", in_val, negate, out_val);
        end

        // Test 3: negate=0, in_val=127 -> 127 (pass-through)
        in_val = 8'd127; negate = 1'b0; #10;
        if (out_val === 8'd127) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 3: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: in_val=%0d negate=%b out_val=%0d (expected 127)", in_val, negate, out_val);
        end

        // Test 4: negate=0, in_val=255 -> 255 (pass-through)
        in_val = 8'd255; negate = 1'b0; #10;
        if (out_val === 8'd255) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 4: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: in_val=%0d negate=%b out_val=%0d (expected 255)", in_val, negate, out_val);
        end

        // Test 5: negate=0, in_val=128 -> 128 (pass-through)
        in_val = 8'd128; negate = 1'b0; #10;
        if (out_val === 8'd128) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 5: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: in_val=%0d negate=%b out_val=%0d (expected 128)", in_val, negate, out_val);
        end

        // Test 6: negate=0, in_val=42 -> 42 (pass-through arbitrary)
        in_val = 8'd42; negate = 1'b0; #10;
        if (out_val === 8'd42) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 6: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: in_val=%0d negate=%b out_val=%0d (expected 42)", in_val, negate, out_val);
        end

        // Test 7: negate=0, in_val=200 -> 200 (pass-through large)
        in_val = 8'd200; negate = 1'b0; #10;
        if (out_val === 8'd200) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 7: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: in_val=%0d negate=%b out_val=%0d (expected 200)", in_val, negate, out_val);
        end

        // Test 8: negate=1, in_val=0 -> 0 (negation of zero is zero)
        in_val = 8'd0; negate = 1'b1; #10;
        if (out_val === 8'd0) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 8: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: in_val=%0d negate=%b out_val=%0d (expected 0)", in_val, negate, out_val);
        end

        // Test 9: negate=1, in_val=1 -> 255 (-1 in 8-bit = 255)
        in_val = 8'd1; negate = 1'b1; #10;
        if (out_val === 8'd255) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 9: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: in_val=%0d negate=%b out_val=%0d (expected 255)", in_val, negate, out_val);
        end

        // Test 10: negate=1, in_val=127 -> 129 (-127 in 8-bit = 129)
        in_val = 8'd127; negate = 1'b1; #10;
        if (out_val === 8'd129) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 10: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: in_val=%0d negate=%b out_val=%0d (expected 129)", in_val, negate, out_val);
        end

        // Test 11: negate=1, in_val=128 -> 128 (-128 in 8-bit = 128)
        in_val = 8'd128; negate = 1'b1; #10;
        if (out_val === 8'd128) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 11: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: in_val=%0d negate=%b out_val=%0d (expected 128)", in_val, negate, out_val);
        end

        // Test 12: negate=1, in_val=255 -> 1 (-255 in 8-bit = 1)
        in_val = 8'd255; negate = 1'b1; #10;
        if (out_val === 8'd1) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 12: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: in_val=%0d negate=%b out_val=%0d (expected 1)", in_val, negate, out_val);
        end

        // Test 13: negate=1, in_val=2 -> 254
        in_val = 8'd2; negate = 1'b1; #10;
        if (out_val === 8'd254) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 13: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: in_val=%0d negate=%b out_val=%0d (expected 254)", in_val, negate, out_val);
        end

        // Test 14: negate=1, in_val=100 -> 156
        in_val = 8'd100; negate = 1'b1; #10;
        if (out_val === 8'd156) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 14: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: in_val=%0d negate=%b out_val=%0d (expected 156)", in_val, negate, out_val);
        end

        // Test 15: negate=1, in_val=50 -> 206
        in_val = 8'd50; negate = 1'b1; #10;
        if (out_val === 8'd206) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 15: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: in_val=%0d negate=%b out_val=%0d (expected 206)", in_val, negate, out_val);
        end

        // Test 16: negate=1, in_val=200 -> 56
        in_val = 8'd200; negate = 1'b1; #10;
        if (out_val === 8'd56) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 16: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: in_val=%0d negate=%b out_val=%0d (expected 56)", in_val, negate, out_val);
        end

        // Test 17: negate=0, in_val=170 -> 170 (pass-through 0xAA)
        in_val = 8'd170; negate = 1'b0; #10;
        if (out_val === 8'd170) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 17: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: in_val=%0d negate=%b out_val=%0d (expected 170)", in_val, negate, out_val);
        end

        // Test 18: negate=1, in_val=170 -> 86 (-170 = 86)
        in_val = 8'd170; negate = 1'b1; #10;
        if (out_val === 8'd86) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 18: in_val=%0d negate=%b out_val=%0d", in_val, negate, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: in_val=%0d negate=%b out_val=%0d (expected 86)", in_val, negate, out_val);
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
