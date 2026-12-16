`timescale 1ns/1ps

module tb_comp_tree_min8;

    reg [7:0] in0, in1, in2, in3, in4, in5, in6, in7;
    wire [7:0] min_val;
    wire [2:0] min_idx;

    comp_tree_min8 uut (
        .in0(in0), .in1(in1), .in2(in2), .in3(in3),
        .in4(in4), .in5(in5), .in6(in6), .in7(in7),
        .min_val(min_val),
        .min_idx(min_idx)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [7:0] t_in0, t_in1, t_in2, t_in3, t_in4, t_in5, t_in6, t_in7;
        input [7:0] exp_val;
        input [2:0] exp_idx;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            in0 = t_in0; in1 = t_in1; in2 = t_in2; in3 = t_in3;
            in4 = t_in4; in5 = t_in5; in6 = t_in6; in7 = t_in7;
            #10;
            if (min_val === exp_val && min_idx === exp_idx) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - val=%0d(exp %0d) idx=%0d(exp %0d)",
                         test_num, test_desc, min_val, exp_val, min_idx, exp_idx);
            end
        end
    endtask

    // For random-ish test generation
    reg [7:0] vals [0:7];
    reg [7:0] exp_min;
    reg [2:0] exp_idx_r;
    integer i, j;
    reg [31:0] seed_val;

    initial begin
        $display("Testing 8-input Comparator Tree Minimum Finder...");

        // Test 1: All same value
        check(8'd50, 8'd50, 8'd50, 8'd50, 8'd50, 8'd50, 8'd50, 8'd50,
              8'd50, 3'd0, "all same 50");

        // Test 2: All zeros
        check(8'd0, 8'd0, 8'd0, 8'd0, 8'd0, 8'd0, 8'd0, 8'd0,
              8'd0, 3'd0, "all zeros");

        // Test 3: All max
        check(8'd255, 8'd255, 8'd255, 8'd255, 8'd255, 8'd255, 8'd255, 8'd255,
              8'd255, 3'd0, "all 255");

        // Test 4: Min at index 0
        check(8'd10, 8'd20, 8'd30, 8'd40, 8'd50, 8'd60, 8'd70, 8'd80,
              8'd10, 3'd0, "min at idx 0");

        // Test 5: Min at index 1
        check(8'd20, 8'd10, 8'd30, 8'd40, 8'd50, 8'd60, 8'd70, 8'd80,
              8'd10, 3'd1, "min at idx 1");

        // Test 6: Min at index 2
        check(8'd20, 8'd30, 8'd10, 8'd40, 8'd50, 8'd60, 8'd70, 8'd80,
              8'd10, 3'd2, "min at idx 2");

        // Test 7: Min at index 3
        check(8'd20, 8'd30, 8'd40, 8'd10, 8'd50, 8'd60, 8'd70, 8'd80,
              8'd10, 3'd3, "min at idx 3");

        // Test 8: Min at index 4
        check(8'd20, 8'd30, 8'd40, 8'd50, 8'd10, 8'd60, 8'd70, 8'd80,
              8'd10, 3'd4, "min at idx 4");

        // Test 9: Min at index 5
        check(8'd20, 8'd30, 8'd40, 8'd50, 8'd60, 8'd10, 8'd70, 8'd80,
              8'd10, 3'd5, "min at idx 5");

        // Test 10: Min at index 6
        check(8'd20, 8'd30, 8'd40, 8'd50, 8'd60, 8'd70, 8'd10, 8'd80,
              8'd10, 3'd6, "min at idx 6");

        // Test 11: Min at index 7
        check(8'd20, 8'd30, 8'd40, 8'd50, 8'd60, 8'd70, 8'd80, 8'd10,
              8'd10, 3'd7, "min at idx 7");

        // Test 12: Descending order
        check(8'd80, 8'd70, 8'd60, 8'd50, 8'd40, 8'd30, 8'd20, 8'd10,
              8'd10, 3'd7, "descending");

        // Test 13: Two same minimums - lower index wins
        check(8'd10, 8'd10, 8'd30, 8'd40, 8'd50, 8'd60, 8'd70, 8'd80,
              8'd10, 3'd0, "tie idx 0 and 1");

        // Test 14: Tie at idx 3 and 5
        check(8'd50, 8'd60, 8'd70, 8'd10, 8'd80, 8'd10, 8'd90, 8'd100,
              8'd10, 3'd3, "tie idx 3 and 5");

        // Test 15: Tie at idx 6 and 7
        check(8'd50, 8'd60, 8'd70, 8'd80, 8'd90, 8'd100, 8'd5, 8'd5,
              8'd5, 3'd6, "tie idx 6 and 7");

        // Test 16: All same except one
        check(8'd100, 8'd100, 8'd100, 8'd100, 8'd100, 8'd100, 8'd100, 8'd1,
              8'd1, 3'd7, "one unique min at 7");

        // Test 17: Min value 0
        check(8'd100, 8'd200, 8'd50, 8'd0, 8'd150, 8'd75, 8'd25, 8'd250,
              8'd0, 3'd3, "min is zero at idx 3");

        // Test 18: Max at boundaries
        check(8'd1, 8'd255, 8'd255, 8'd255, 8'd255, 8'd255, 8'd255, 8'd255,
              8'd1, 3'd0, "min 1 at idx 0 rest 255");

        // Test 19: Consecutive values
        check(8'd8, 8'd7, 8'd6, 8'd5, 8'd4, 8'd3, 8'd2, 8'd1,
              8'd1, 3'd7, "consecutive descending");

        // Test 20: Consecutive ascending
        check(8'd1, 8'd2, 8'd3, 8'd4, 8'd5, 8'd6, 8'd7, 8'd8,
              8'd1, 3'd0, "consecutive ascending");

        // Pseudo-random tests using deterministic pattern
        seed_val = 32'd12345;
        for (i = 0; i < 50; i = i + 1) begin
            // Generate 8 values with simple PRNG
            for (j = 0; j < 8; j = j + 1) begin
                seed_val = seed_val * 1103515245 + 12345;
                vals[j] = seed_val[23:16];
            end

            // Find expected min and idx
            exp_min = vals[0];
            exp_idx_r = 3'd0;
            for (j = 1; j < 8; j = j + 1) begin
                if (vals[j] < exp_min) begin
                    exp_min = vals[j];
                    exp_idx_r = j[2:0];
                end
            end

            check(vals[0], vals[1], vals[2], vals[3],
                  vals[4], vals[5], vals[6], vals[7],
                  exp_min, exp_idx_r, "pseudo-random");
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

endmodule
