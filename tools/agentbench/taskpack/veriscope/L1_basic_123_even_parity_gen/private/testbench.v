`timescale 1ns/1ps

module tb_even_parity_gen;
    reg [7:0] data;
    wire parity;

    // Instantiate the module under test
    even_parity_gen uut (
        .data(data),
        .parity(parity)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    // Storage for test vectors
    reg [7:0] test_data [0:19];
    reg       test_exp  [0:19];
    integer t;

    initial begin
        $display("Testing even_parity_gen...");

        // Define test vectors: {data, expected_parity}
        test_data[0]  = 8'h00; test_exp[0]  = 1'b0; // 0 ones -> even -> 0
        test_data[1]  = 8'h01; test_exp[1]  = 1'b1; // 1 one  -> odd  -> 1
        test_data[2]  = 8'h03; test_exp[2]  = 1'b0; // 2 ones -> even -> 0
        test_data[3]  = 8'h07; test_exp[3]  = 1'b1; // 3 ones -> odd  -> 1
        test_data[4]  = 8'h0F; test_exp[4]  = 1'b0; // 4 ones -> even -> 0
        test_data[5]  = 8'h1F; test_exp[5]  = 1'b1; // 5 ones -> odd  -> 1
        test_data[6]  = 8'h3F; test_exp[6]  = 1'b0; // 6 ones -> even -> 0
        test_data[7]  = 8'h7F; test_exp[7]  = 1'b1; // 7 ones -> odd  -> 1
        test_data[8]  = 8'hFF; test_exp[8]  = 1'b0; // 8 ones -> even -> 0
        test_data[9]  = 8'h80; test_exp[9]  = 1'b1; // 1 one  -> odd  -> 1
        test_data[10] = 8'hA5; test_exp[10] = 1'b0; // 10100101: 4 ones -> even -> 0
        test_data[11] = 8'h5A; test_exp[11] = 1'b0; // 01011010: 4 ones -> even -> 0
        test_data[12] = 8'hAA; test_exp[12] = 1'b0; // 10101010: 4 ones -> even -> 0
        test_data[13] = 8'h55; test_exp[13] = 1'b0; // 01010101: 4 ones -> even -> 0
        test_data[14] = 8'hC3; test_exp[14] = 1'b0; // 11000011: 4 ones -> even -> 0
        test_data[15] = 8'h81; test_exp[15] = 1'b0; // 10000001: 2 ones -> even -> 0
        test_data[16] = 8'h42; test_exp[16] = 1'b0; // 01000010: 2 ones -> even -> 0
        test_data[17] = 8'hE0; test_exp[17] = 1'b1; // 11100000: 3 ones -> odd  -> 1
        test_data[18] = 8'hFE; test_exp[18] = 1'b1; // 11111110: 7 ones -> odd  -> 1
        test_data[19] = 8'h11; test_exp[19] = 1'b0; // 00010001: 2 ones -> even -> 0

        // Run all test vectors from the array
        for (t = 0; t < 20; t = t + 1) begin
            data = test_data[t];
            #10;
            if (parity === test_exp[t]) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: data=%h, parity=%b", t+1, data, parity);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: data=%h, parity=%b (expected %b)", t+1, data, parity, test_exp[t]);
            end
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
