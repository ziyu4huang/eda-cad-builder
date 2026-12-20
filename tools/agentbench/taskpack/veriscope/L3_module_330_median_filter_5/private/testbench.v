`timescale 1ns/1ps

module tb_median_filter_5;

    reg [7:0] in0, in1, in2, in3, in4;
    wire [7:0] median;

    median_filter_5 uut (
        .in0(in0),
        .in1(in1),
        .in2(in2),
        .in3(in3),
        .in4(in4),
        .median(median)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_median;
        input [7:0] i0, i1, i2, i3, i4;
        input [7:0] expected;
        input [255:0] test_desc;
        begin
            in0 = i0; in1 = i1; in2 = i2; in3 = i3; in4 = i4;
            #10;
            test_num = test_num + 1;
            if (median === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - in={%0d,%0d,%0d,%0d,%0d} median=%0d (exp %0d)",
                         test_num, test_desc, i0, i1, i2, i3, i4, median, expected);
            end
        end
    endtask

    // Simple LFSR for pseudo-random test generation
    reg [15:0] lfsr;
    function [7:0] next_rand;
        input dummy;
        begin
            lfsr = {lfsr[14:0], lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10]};
            next_rand = lfsr[7:0];
        end
    endfunction

    // Function to compute median in testbench
    // Sort 5 values and return middle
    reg [7:0] sort_arr [0:4];
    reg [7:0] sort_temp;
    integer si, sj;

    task compute_expected_median;
        input [7:0] i0, i1, i2, i3, i4;
        output [7:0] exp_median;
        begin
            sort_arr[0] = i0;
            sort_arr[1] = i1;
            sort_arr[2] = i2;
            sort_arr[3] = i3;
            sort_arr[4] = i4;
            // Bubble sort
            for (si = 0; si < 4; si = si + 1) begin
                for (sj = 0; sj < 4 - si; sj = sj + 1) begin
                    if (sort_arr[sj] > sort_arr[sj+1]) begin
                        sort_temp = sort_arr[sj];
                        sort_arr[sj] = sort_arr[sj+1];
                        sort_arr[sj+1] = sort_temp;
                    end
                end
            end
            exp_median = sort_arr[2];
        end
    endtask

    reg [7:0] rand_in0, rand_in1, rand_in2, rand_in3, rand_in4;
    reg [7:0] exp_med;
    integer ri;

    initial begin
        $display("Testing 5-Input 8-Bit Median Filter...");
        lfsr = 16'hACE1;

        // Specific test vectors
        check_median(8'd10, 8'd30, 8'd20, 8'd50, 8'd40, 8'd30, "Basic case");
        check_median(8'd0, 8'd0, 8'd0, 8'd0, 8'd0, 8'd0, "All zeros");
        check_median(8'd255, 8'd255, 8'd255, 8'd255, 8'd255, 8'd255, "All 255");
        check_median(8'd1, 8'd2, 8'd3, 8'd4, 8'd5, 8'd3, "Ascending");
        check_median(8'd5, 8'd4, 8'd3, 8'd2, 8'd1, 8'd3, "Descending");
        check_median(8'd100, 8'd50, 8'd150, 8'd200, 8'd0, 8'd100, "Mixed values");
        check_median(8'd10, 8'd10, 8'd10, 8'd20, 8'd30, 8'd10, "Duplicates low");
        check_median(8'd1, 8'd1, 8'd1, 8'd1, 8'd2, 8'd1, "Almost all same");
        check_median(8'd100, 8'd200, 8'd100, 8'd200, 8'd150, 8'd150, "Symmetric pairs");
        check_median(8'd0, 8'd255, 8'd0, 8'd255, 8'd128, 8'd128, "Extremes + mid");
        check_median(8'd42, 8'd42, 8'd42, 8'd42, 8'd42, 8'd42, "All same 42");
        check_median(8'd1, 8'd255, 8'd128, 8'd64, 8'd192, 8'd128, "Spread values");
        check_median(8'd0, 8'd0, 8'd0, 8'd255, 8'd255, 8'd0, "3 zeros 2 maxs");
        check_median(8'd255, 8'd0, 8'd0, 8'd0, 8'd255, 8'd0, "2 max 3 zeros");
        check_median(8'd128, 8'd127, 8'd129, 8'd126, 8'd130, 8'd128, "Tight cluster");
        check_median(8'd3, 8'd1, 8'd4, 8'd1, 8'd5, 8'd3, "Pi digits");
        check_median(8'd7, 8'd7, 8'd3, 8'd3, 8'd5, 8'd5, "Pairs + mid");
        check_median(8'd200, 8'd100, 8'd200, 8'd100, 8'd200, 8'd200, "3 high 2 low");
        check_median(8'd50, 8'd40, 8'd30, 8'd20, 8'd10, 8'd30, "Desc 10s");
        check_median(8'd254, 8'd253, 8'd255, 8'd252, 8'd251, 8'd253, "Near max");

        // Random test vectors
        for (ri = 0; ri < 50; ri = ri + 1) begin
            rand_in0 = next_rand(0);
            rand_in1 = next_rand(0);
            rand_in2 = next_rand(0);
            rand_in3 = next_rand(0);
            rand_in4 = next_rand(0);
            compute_expected_median(rand_in0, rand_in1, rand_in2, rand_in3, rand_in4, exp_med);

            in0 = rand_in0;
            in1 = rand_in1;
            in2 = rand_in2;
            in3 = rand_in3;
            in4 = rand_in4;
            #10;
            test_num = test_num + 1;
            if (median === exp_med) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: Random - in={%0d,%0d,%0d,%0d,%0d} median=%0d (exp %0d)",
                         test_num, rand_in0, rand_in1, rand_in2, rand_in3, rand_in4, median, exp_med);
            end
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
