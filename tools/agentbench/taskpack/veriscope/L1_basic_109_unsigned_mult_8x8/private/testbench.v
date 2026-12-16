`timescale 1ns/1ps

module tb_unsigned_mult_8x8;
    reg [7:0] a;
    reg [7:0] b;
    wire [15:0] product;

    // Instantiate the module under test
    unsigned_mult_8x8 uut (
        .a(a),
        .b(b),
        .product(product)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing unsigned_mult_8x8...");

        // Test 1: 0 * 0 = 0
        a = 8'd0; b = 8'd0; #10;
        if (product === 16'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: 0*0, expected 0, got %0d", product);
        end

        // Test 2: 1 * 1 = 1
        a = 8'd1; b = 8'd1; #10;
        if (product === 16'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: 1*1, expected 1, got %0d", product);
        end

        // Test 3: 255 * 255 = 65025
        a = 8'd255; b = 8'd255; #10;
        if (product === 16'd65025) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: 255*255, expected 65025, got %0d", product);
        end

        // Test 4: 0 * 255 = 0
        a = 8'd0; b = 8'd255; #10;
        if (product === 16'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: 0*255, expected 0, got %0d", product);
        end

        // Test 5: 255 * 0 = 0
        a = 8'd255; b = 8'd0; #10;
        if (product === 16'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: 255*0, expected 0, got %0d", product);
        end

        // Test 6: 1 * 255 = 255
        a = 8'd1; b = 8'd255; #10;
        if (product === 16'd255) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: 1*255, expected 255, got %0d", product);
        end

        // Test 7: 255 * 1 = 255
        a = 8'd255; b = 8'd1; #10;
        if (product === 16'd255) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: 255*1, expected 255, got %0d", product);
        end

        // Test 8: 128 * 2 = 256
        a = 8'd128; b = 8'd2; #10;
        if (product === 16'd256) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: 128*2, expected 256, got %0d", product);
        end

        // Test 9: 10 * 20 = 200
        a = 8'd10; b = 8'd20; #10;
        if (product === 16'd200) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: 10*20, expected 200, got %0d", product);
        end

        // Test 10: 15 * 17 = 255
        a = 8'd15; b = 8'd17; #10;
        if (product === 16'd255) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: 15*17, expected 255, got %0d", product);
        end

        // Test 11: 16 * 16 = 256
        a = 8'd16; b = 8'd16; #10;
        if (product === 16'd256) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: 16*16, expected 256, got %0d", product);
        end

        // Test 12: 100 * 100 = 10000
        a = 8'd100; b = 8'd100; #10;
        if (product === 16'd10000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: 100*100, expected 10000, got %0d", product);
        end

        // Test 13: 200 * 200 = 40000
        a = 8'd200; b = 8'd200; #10;
        if (product === 16'd40000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: 200*200, expected 40000, got %0d", product);
        end

        // Test 14: 2 * 2 = 4 (power of 2)
        a = 8'd2; b = 8'd2; #10;
        if (product === 16'd4) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: 2*2, expected 4, got %0d", product);
        end

        // Test 15: 170 * 85 = 14450 (0xAA * 0x55)
        a = 8'd170; b = 8'd85; #10;
        if (product === 16'd14450) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: 170*85, expected 14450, got %0d", product);
        end

        // Test 16: 37 * 199 = 7363
        a = 8'd37; b = 8'd199; #10;
        if (product === 16'd7363) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: 37*199, expected 7363, got %0d", product);
        end

        // Test 17: 128 * 128 = 16384
        a = 8'd128; b = 8'd128; #10;
        if (product === 16'd16384) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: 128*128, expected 16384, got %0d", product);
        end

        // Test 18: 64 * 250 = 16000
        a = 8'd64; b = 8'd250; #10;
        if (product === 16'd16000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: 64*250, expected 16000, got %0d", product);
        end

        // Test 19: 3 * 85 = 255
        a = 8'd3; b = 8'd85; #10;
        if (product === 16'd255) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: 3*85, expected 255, got %0d", product);
        end

        // Test 20: 254 * 2 = 508
        a = 8'd254; b = 8'd2; #10;
        if (product === 16'd508) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: 254*2, expected 508, got %0d", product);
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
