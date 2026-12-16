`timescale 1ns/1ps

module tb_seven_seg_decoder;
    reg [3:0] bcd;
    wire [6:0] seg;

    // Instantiate the module under test
    seven_seg_decoder uut (

        .bcd(bcd),
        .seg(seg)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing seven_seg_decoder...");

        // Test 1
        bcd = 4'h0; #10;
        if ((seg === 7'h3f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        bcd = 4'h1; #10;
        if ((seg === 7'h6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        bcd = 4'h2; #10;
        if ((seg === 7'h5b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        bcd = 4'h3; #10;
        if ((seg === 7'h4f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        bcd = 4'h4; #10;
        if ((seg === 7'h66)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        bcd = 4'h5; #10;
        if ((seg === 7'h6d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        bcd = 4'h6; #10;
        if ((seg === 7'h7d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        bcd = 4'h7; #10;
        if ((seg === 7'h7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        bcd = 4'h8; #10;
        if ((seg === 7'h7f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        bcd = 4'h9; #10;
        if ((seg === 7'h6f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        bcd = 4'ha; #10;
        if ((seg === 7'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        bcd = 4'hb; #10;
        if ((seg === 7'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        bcd = 4'hc; #10;
        if ((seg === 7'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        bcd = 4'hd; #10;
        if ((seg === 7'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        bcd = 4'he; #10;
        if ((seg === 7'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        bcd = 4'hf; #10;
        if ((seg === 7'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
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
