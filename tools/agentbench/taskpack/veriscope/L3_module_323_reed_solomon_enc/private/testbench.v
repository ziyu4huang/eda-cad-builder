`timescale 1ns/1ps

module tb_rs_encoder_4_2;

    reg clk;
    reg rst;
    reg [3:0] data_in;
    reg data_valid;
    wire [3:0] parity_out;
    wire parity_valid;
    wire busy;

    rs_encoder_4_2 uut (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .data_valid(data_valid),
        .parity_out(parity_out),
        .parity_valid(parity_valid),
        .busy(busy)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Task to encode 4 data symbols and check 2 parity symbols
    task encode_and_check;
        input [3:0] d3, d2, d1, d0;
        input [3:0] exp_p1, exp_p0;
        input [255:0] test_desc;
        begin
            // Feed 4 data symbols
            data_in = d3; data_valid = 1;
            @(posedge clk); #1;
            data_in = d2;
            @(posedge clk); #1;
            data_in = d1;
            @(posedge clk); #1;
            data_in = d0;
            @(posedge clk); #1;
            data_valid = 0; data_in = 4'd0;

            // Wait for first parity symbol
            @(posedge clk); #1;
            test_num = test_num + 1;
            if (parity_valid === 1'b1 && parity_out === exp_p1) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s parity1 - got %0d (exp %0d), pv=%b (exp 1)",
                         test_num, test_desc, parity_out, exp_p1, parity_valid);
            end

            // Wait for second parity symbol
            @(posedge clk); #1;
            test_num = test_num + 1;
            if (parity_valid === 1'b1 && parity_out === exp_p0) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s parity0 - got %0d (exp %0d), pv=%b (exp 1)",
                         test_num, test_desc, parity_out, exp_p0, parity_valid);
            end

            // Check busy deasserts and parity_valid goes low
            @(posedge clk); #1;
            test_num = test_num + 1;
            if (busy === 1'b0) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s busy should deassert after parity output",
                         test_num, test_desc);
            end
        end
    endtask

    initial begin
        $display("Testing RS Encoder (4,2) over GF(2^4)...");

        // Initialize
        rst = 1; data_in = 4'd0; data_valid = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Check reset state
        test_num = test_num + 1;
        if (busy === 1'b0 && parity_valid === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state - busy=%b pv=%b (exp 0,0)",
                     test_num, busy, parity_valid);
        end

        rst = 0;
        @(posedge clk); #1;

        // Test 1: All zeros -> parity [0, 0]
        encode_and_check(4'd0, 4'd0, 4'd0, 4'd0, 4'd0, 4'd0, "All zeros");

        // Wait idle
        @(posedge clk); #1;

        // Test 2: [1, 0, 0, 0] -> parity [7, 8]
        encode_and_check(4'd1, 4'd0, 4'd0, 4'd0, 4'd7, 4'd8, "[1,0,0,0]");

        @(posedge clk); #1;

        // Test 3: [0, 0, 0, 1] -> parity [6, 8]
        encode_and_check(4'd0, 4'd0, 4'd0, 4'd1, 4'd6, 4'd8, "[0,0,0,1]");

        @(posedge clk); #1;

        // Test 4: [1, 2, 3, 4] -> parity [12, 3]
        encode_and_check(4'd1, 4'd2, 4'd3, 4'd4, 4'd12, 4'd3, "[1,2,3,4]");

        @(posedge clk); #1;

        // Test 5: [15, 15, 15, 15] -> parity [10, 9]
        encode_and_check(4'd15, 4'd15, 4'd15, 4'd15, 4'd10, 4'd9, "[15,15,15,15]");

        @(posedge clk); #1;

        // Test 6: [5, 10, 3, 7] -> parity [1, 6]
        encode_and_check(4'd5, 4'd10, 4'd3, 4'd7, 4'd1, 4'd6, "[5,10,3,7]");

        @(posedge clk); #1;

        // Test 7: [8, 4, 2, 1] -> parity [2, 10]
        encode_and_check(4'd8, 4'd4, 4'd2, 4'd1, 4'd2, 4'd10, "[8,4,2,1]");

        @(posedge clk); #1;

        // Test 8: [6, 9, 12, 3] -> parity [10, 14]
        encode_and_check(4'd6, 4'd9, 4'd12, 4'd3, 4'd10, 4'd14, "[6,9,12,3]");

        @(posedge clk); #1;

        // Test 9: [7, 7, 7, 7] -> parity [11, 15]
        encode_and_check(4'd7, 4'd7, 4'd7, 4'd7, 4'd11, 4'd15, "[7,7,7,7]");

        @(posedge clk); #1;

        // Test 10: [1, 1, 1, 1] -> parity [15, 4]
        encode_and_check(4'd1, 4'd1, 4'd1, 4'd1, 4'd15, 4'd4, "[1,1,1,1]");

        @(posedge clk); #1;

        // Test 11: Check busy goes high during encoding
        test_num = test_num + 1;
        data_in = 4'd3; data_valid = 1;
        @(posedge clk); #1;
        if (busy === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: busy should be high after first data symbol", test_num);
        end
        data_in = 4'd3;
        @(posedge clk); #1;
        data_in = 4'd3;
        @(posedge clk); #1;
        data_in = 4'd3;
        @(posedge clk); #1;
        data_valid = 0; data_in = 0;
        // Wait for parity to complete
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 12: Back-to-back encodings [2, 0, 0, 0] -> parity [14, 3]
        encode_and_check(4'd2, 4'd0, 4'd0, 4'd0, 4'd14, 4'd3, "[2,0,0,0]");

        @(posedge clk); #1;

        // Test 13: [0, 1, 0, 0] -> parity [1, 1]
        encode_and_check(4'd0, 4'd1, 4'd0, 4'd0, 4'd1, 4'd1, "[0,1,0,0]");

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
