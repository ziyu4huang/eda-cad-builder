`timescale 1ns/1ps

module tb_aes_mixcolumns;

    reg [31:0] col_in;
    wire [31:0] col_out;

    aes_mixcolumns uut (
        .col_in(col_in),
        .col_out(col_out)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [31:0] expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            #1;
            if (col_out !== expected) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %h exp %h", test_num, desc, col_out, expected);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing AES MixColumns...");

        // Test 1: Known AES test vector from FIPS 197
        // Input column: db 13 53 45 -> Output: 8e 4d a1 bc
        col_in = 32'hdb135345;
        check(32'h8e4da1bc, "FIPS vector db135345");

        // Test 2: Another FIPS test vector
        // Input: f2 0a 22 5c -> Output: 9f dc 58 9d
        col_in = 32'hf20a225c;
        check(32'h9fdc589d, "FIPS vector f20a225c");

        // Test 3: All zeros
        col_in = 32'h00000000;
        check(32'h00000000, "All zeros");

        // Test 4: Input: 01 01 01 01
        // r0 = 2*01 ^ 3*01 ^ 01 ^ 01 = 02 ^ 03 ^ 01 ^ 01 = 01
        // All rows same: 01 01 01 01
        col_in = 32'h01010101;
        check(32'h01010101, "All ones");

        // Test 5: Input: d4 bf 5d 30 -> Output: 04 66 81 e5
        col_in = 32'hd4bf5d30;
        check(32'h046681e5, "FIPS vector d4bf5d30");

        // Test 6: Input: e0 b4 52 ae -> Output: e0 cb 19 9a
        col_in = 32'he0b452ae;
        check(32'he0cb199a, "FIPS vector e0b452ae");

        // Test 7: Single byte set: 80 00 00 00
        // r0 = 2*80 = 1b (since MSB set), r1 = 80, r2 = 80, r3 = 3*80 = 1b^80 = 9b
        col_in = 32'h80000000;
        check(32'h1b80809b, "MSB set: 80000000");

        // Test 8: Input: ff ff ff ff
        // xtime(ff) = fe ^ 1b = e5
        // x3(ff) = e5 ^ ff = 1a
        // r0 = e5 ^ 1a ^ ff ^ ff = e5 ^ 1a = ff  wait...
        // r0 = 2*ff ^ 3*ff ^ ff ^ ff = e5 ^ 1a ^ ff ^ ff = e5 ^ 1a ^ 00 = ff
        // Hmm, let me recompute: e5 ^ 1a = ff, ff ^ ff = 00, so r0 = ff ^ 00 = ff
        // All identical inputs -> r0=r1=r2=r3 due to symmetry when all inputs equal
        // Actually: 2a ^ 3a ^ a ^ a = 2a ^ 3a = (2a ^ a) ^ 2a = 3a ^ 2a wait that's not right
        // Let's be precise: 2*ff ^ 3*ff ^ 1*ff ^ 1*ff
        // = e5 ^ 1a ^ ff ^ ff = e5 ^ 1a ^ 00 = e5 ^ 1a = ff
        // By symmetry all rows give ff
        col_in = 32'hffffffff;
        check(32'hffffffff, "All ff");

        // Test 9: Input: 63 53 e0 8c -> Output: 5f 72 64 15
        col_in = 32'h6353e08c;
        check(32'h5f726415, "FIPS vector 6353e08c");

        // Test 10: Input: 2d 26 31 4c -> Output: 4d 7e bd f8
        col_in = 32'h2d26314c;
        check(32'h4d7ebdf8, "vector 2d26314c");

        // Test 11: Input: 01 00 00 00
        // r0 = 2*01 ^ 3*00 ^ 00 ^ 00 = 02
        // r1 = 01 ^ 2*00 ^ 3*00 ^ 00 = 01
        // r2 = 01 ^ 00 ^ 2*00 ^ 3*00 = 01
        // r3 = 3*01 ^ 00 ^ 00 ^ 2*00 = 03
        col_in = 32'h01000000;
        check(32'h02010103, "Unit vector 01000000");

        // Test 12: Input: 00 01 00 00
        // r0 = 2*00 ^ 3*01 ^ 00 ^ 00 = 03
        // r1 = 00 ^ 2*01 ^ 3*00 ^ 00 = 02
        // r2 = 00 ^ 01 ^ 2*00 ^ 3*00 = 01
        // r3 = 3*00 ^ 01 ^ 00 ^ 2*00 = 01
        col_in = 32'h00010000;
        check(32'h03020101, "Unit vector 00010000");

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

    initial begin
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
