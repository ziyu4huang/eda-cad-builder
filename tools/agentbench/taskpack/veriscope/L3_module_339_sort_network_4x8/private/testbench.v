`timescale 1ns/1ps

module tb_sort_network_4x8;

    reg  [7:0] in0, in1, in2, in3;
    wire [7:0] out0, out1, out2, out3;

    sort_network_4x8 uut (
        .in0(in0), .in1(in1), .in2(in2), .in3(in3),
        .out0(out0), .out1(out1), .out2(out2), .out3(out3)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_sorted;
        input [7:0] e0, e1, e2, e3;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (out0 === e0 && out1 === e1 && out2 === e2 && out3 === e3) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got {%0d,%0d,%0d,%0d} exp {%0d,%0d,%0d,%0d}",
                         test_num, test_desc, out0, out1, out2, out3, e0, e1, e2, e3);
            end
        end
    endtask

    // Task to verify sorting property
    task check_sort_property;
        input [255:0] test_desc;
        reg ok;
        begin
            test_num = test_num + 1;
            ok = 1;
            // Check ascending order
            if (out0 > out1 || out1 > out2 || out2 > out3) ok = 0;
            // Check permutation: sum and xor must match
            if ((in0 + in1 + in2 + in3) !== (out0 + out1 + out2 + out3)) ok = 0;
            if ((in0 ^ in1 ^ in2 ^ in3) !== (out0 ^ out1 ^ out2 ^ out3)) ok = 0;

            if (ok) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - in {%0d,%0d,%0d,%0d} out {%0d,%0d,%0d,%0d}",
                         test_num, test_desc, in0, in1, in2, in3, out0, out1, out2, out3);
            end
        end
    endtask

    integer i;
    reg [31:0] rand_val;

    initial begin
        $display("Testing 4-Input 8-bit Sorting Network...");

        // Test 1: Already sorted
        in0 = 8'd1; in1 = 8'd2; in2 = 8'd3; in3 = 8'd4;
        #10;
        check_sorted(8'd1, 8'd2, 8'd3, 8'd4, "Already sorted");

        // Test 2: Reverse sorted
        in0 = 8'd4; in1 = 8'd3; in2 = 8'd2; in3 = 8'd1;
        #10;
        check_sorted(8'd1, 8'd2, 8'd3, 8'd4, "Reverse sorted");

        // Test 3: All equal
        in0 = 8'd42; in1 = 8'd42; in2 = 8'd42; in3 = 8'd42;
        #10;
        check_sorted(8'd42, 8'd42, 8'd42, 8'd42, "All equal");

        // Test 4: All zeros
        in0 = 8'd0; in1 = 8'd0; in2 = 8'd0; in3 = 8'd0;
        #10;
        check_sorted(8'd0, 8'd0, 8'd0, 8'd0, "All zeros");

        // Test 5: All 255
        in0 = 8'd255; in1 = 8'd255; in2 = 8'd255; in3 = 8'd255;
        #10;
        check_sorted(8'd255, 8'd255, 8'd255, 8'd255, "All 255");

        // Test 6: Min and max
        in0 = 8'd255; in1 = 8'd0; in2 = 8'd255; in3 = 8'd0;
        #10;
        check_sorted(8'd0, 8'd0, 8'd255, 8'd255, "Min and max interleaved");

        // Test 7: Single different
        in0 = 8'd100; in1 = 8'd100; in2 = 8'd50; in3 = 8'd100;
        #10;
        check_sorted(8'd50, 8'd100, 8'd100, 8'd100, "Single different low");

        // Test 8: Single different high
        in0 = 8'd10; in1 = 8'd10; in2 = 8'd200; in3 = 8'd10;
        #10;
        check_sorted(8'd10, 8'd10, 8'd10, 8'd200, "Single different high");

        // Test 9: Permutation {3,1,4,2}
        in0 = 8'd30; in1 = 8'd10; in2 = 8'd40; in3 = 8'd20;
        #10;
        check_sorted(8'd10, 8'd20, 8'd30, 8'd40, "Perm 3142");

        // Test 10: Permutation {4,2,1,3}
        in0 = 8'd200; in1 = 8'd100; in2 = 8'd50; in3 = 8'd150;
        #10;
        check_sorted(8'd50, 8'd100, 8'd150, 8'd200, "Perm 4213");

        // Test 11: {2,4,1,3}
        in0 = 8'd20; in1 = 8'd40; in2 = 8'd10; in3 = 8'd30;
        #10;
        check_sorted(8'd10, 8'd20, 8'd30, 8'd40, "Perm 2413");

        // Test 12: {1,3,2,4}
        in0 = 8'd5; in1 = 8'd15; in2 = 8'd10; in3 = 8'd20;
        #10;
        check_sorted(8'd5, 8'd10, 8'd15, 8'd20, "Perm 1324");

        // Test 13: Consecutive values
        in0 = 8'd128; in1 = 8'd127; in2 = 8'd129; in3 = 8'd126;
        #10;
        check_sorted(8'd126, 8'd127, 8'd128, 8'd129, "Consecutive");

        // Test 14: Large spread
        in0 = 8'd1; in1 = 8'd254; in2 = 8'd128; in3 = 8'd64;
        #10;
        check_sorted(8'd1, 8'd64, 8'd128, 8'd254, "Large spread");

        // Test 15: Two pairs
        in0 = 8'd80; in1 = 8'd40; in2 = 8'd80; in3 = 8'd40;
        #10;
        check_sorted(8'd40, 8'd40, 8'd80, 8'd80, "Two pairs");

        // Tests 16-25: Random tests
        for (i = 0; i < 10; i = i + 1) begin
            rand_val = $random;
            in0 = rand_val[7:0];
            in1 = rand_val[15:8];
            in2 = rand_val[23:16];
            in3 = rand_val[31:24];
            #10;
            check_sort_property("Random sort test");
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
        #50000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
