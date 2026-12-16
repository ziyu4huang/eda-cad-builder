`timescale 1ns/1ps

module tb_huffman_dec;

    reg clk, rst;
    reg bit_in, bit_valid;
    wire [7:0] symbol_out;
    wire symbol_valid;

    huffman_dec uut (
        .clk(clk), .rst(rst),
        .bit_in(bit_in), .bit_valid(bit_valid),
        .symbol_out(symbol_out), .symbol_valid(symbol_valid)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Task to send a single bit
    task send_bit;
        input b;
        begin
            bit_in = b;
            bit_valid = 1;
            @(posedge clk); #1;
        end
    endtask

    // Task to check no output
    task check_no_symbol;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (symbol_valid === 1'b0) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - unexpected symbol 0x%02h",
                         test_num, test_desc, symbol_out);
            end
        end
    endtask

    // Task to check symbol output
    task check_symbol;
        input [7:0] exp_symbol;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (symbol_valid === 1'b1 && symbol_out === exp_symbol) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - valid=%b sym=0x%02h (exp valid=1 sym=0x%02h)",
                         test_num, test_desc, symbol_valid, symbol_out, exp_symbol);
            end
        end
    endtask

    initial begin
        $display("Testing Huffman Decoder...");

        // Initialize
        rst = 1;
        bit_in = 0; bit_valid = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Check reset state
        check_no_symbol("Reset state");

        rst = 0;
        @(posedge clk); #1;
        bit_valid = 0;

        // Test 1: Decode 'A' (code: 0, 1 bit)
        send_bit(1'b0);
        check_symbol(8'h41, "Decode A (code=0)");
        bit_valid = 0;
        @(posedge clk); #1;

        // Test 2: Decode 'B' (code: 10, 2 bits)
        send_bit(1'b1);
        check_no_symbol("B: after bit 1");
        send_bit(1'b0);
        check_symbol(8'h42, "Decode B (code=10)");
        bit_valid = 0;
        @(posedge clk); #1;

        // Test 3: Decode 'C' (code: 1100, 4 bits)
        send_bit(1'b1);
        check_no_symbol("C: bit 1");
        send_bit(1'b1);
        check_no_symbol("C: bit 2");
        send_bit(1'b0);
        check_no_symbol("C: bit 3");
        send_bit(1'b0);
        check_symbol(8'h43, "Decode C (code=1100)");
        bit_valid = 0;
        @(posedge clk); #1;

        // Test 4: Decode 'D' (code: 1101, 4 bits)
        send_bit(1'b1);
        check_no_symbol("D: bit 1");
        send_bit(1'b1);
        check_no_symbol("D: bit 2");
        send_bit(1'b0);
        check_no_symbol("D: bit 3");
        send_bit(1'b1);
        check_symbol(8'h44, "Decode D (code=1101)");
        bit_valid = 0;
        @(posedge clk); #1;

        // Test 5: Decode 'E' (code: 1110, 4 bits)
        send_bit(1'b1);
        check_no_symbol("E: bit 1");
        send_bit(1'b1);
        check_no_symbol("E: bit 2");
        send_bit(1'b1);
        check_no_symbol("E: bit 3");
        send_bit(1'b0);
        check_symbol(8'h45, "Decode E (code=1110)");
        bit_valid = 0;
        @(posedge clk); #1;

        // Test 6: Decode 'F' (code: 11110, 5 bits)
        send_bit(1'b1);
        check_no_symbol("F: bit 1");
        send_bit(1'b1);
        check_no_symbol("F: bit 2");
        send_bit(1'b1);
        check_no_symbol("F: bit 3");
        send_bit(1'b1);
        check_no_symbol("F: bit 4");
        send_bit(1'b0);
        check_symbol(8'h46, "Decode F (code=11110)");
        bit_valid = 0;
        @(posedge clk); #1;

        // Test 7: Decode 'G' (code: 111110, 6 bits)
        send_bit(1'b1);
        check_no_symbol("G: bit 1");
        send_bit(1'b1);
        check_no_symbol("G: bit 2");
        send_bit(1'b1);
        check_no_symbol("G: bit 3");
        send_bit(1'b1);
        check_no_symbol("G: bit 4");
        send_bit(1'b1);
        check_no_symbol("G: bit 5");
        send_bit(1'b0);
        check_symbol(8'h47, "Decode G (code=111110)");
        bit_valid = 0;
        @(posedge clk); #1;

        // Test 8: Decode 'H' (code: 111111, 6 bits)
        send_bit(1'b1);
        check_no_symbol("H: bit 1");
        send_bit(1'b1);
        check_no_symbol("H: bit 2");
        send_bit(1'b1);
        check_no_symbol("H: bit 3");
        send_bit(1'b1);
        check_no_symbol("H: bit 4");
        send_bit(1'b1);
        check_no_symbol("H: bit 5");
        send_bit(1'b1);
        check_symbol(8'h48, "Decode H (code=111111)");
        bit_valid = 0;
        @(posedge clk); #1;

        // Test 9: Back-to-back decode: A A (0 0)
        send_bit(1'b0);
        check_symbol(8'h41, "Back-to-back: first A");
        send_bit(1'b0);
        check_symbol(8'h41, "Back-to-back: second A");
        bit_valid = 0;
        @(posedge clk); #1;

        // Test 10: Back-to-back: A B (0 10)
        send_bit(1'b0);
        check_symbol(8'h41, "A then B: A");
        send_bit(1'b1);
        check_no_symbol("A then B: B bit 1");
        send_bit(1'b0);
        check_symbol(8'h42, "A then B: B");
        bit_valid = 0;
        @(posedge clk); #1;

        // Test 11: Decode B A B (10 0 10)
        send_bit(1'b1);
        check_no_symbol("BAB: B bit 1");
        send_bit(1'b0);
        check_symbol(8'h42, "BAB: B");
        send_bit(1'b0);
        check_symbol(8'h41, "BAB: A");
        send_bit(1'b1);
        check_no_symbol("BAB: B2 bit 1");
        send_bit(1'b0);
        check_symbol(8'h42, "BAB: B2");
        bit_valid = 0;
        @(posedge clk); #1;

        // Test 12: bit_valid=0 should hold state
        send_bit(1'b1); // Start of a code
        check_no_symbol("Hold: bit 1");
        bit_valid = 0;
        @(posedge clk); #1;
        check_no_symbol("Hold: bit_valid=0, no change");
        @(posedge clk); #1;
        check_no_symbol("Hold: still waiting");
        // Resume
        send_bit(1'b0);
        check_symbol(8'h42, "Hold: resume gives B");
        bit_valid = 0;
        @(posedge clk); #1;

        // Test 13: Reset mid-decode
        send_bit(1'b1);
        check_no_symbol("Reset mid: bit 1");
        send_bit(1'b1);
        check_no_symbol("Reset mid: bit 2");
        rst = 1;
        @(posedge clk); #1;
        check_no_symbol("Reset mid: cleared");
        rst = 0;
        @(posedge clk); #1;

        // After reset, decode 'A' should work
        send_bit(1'b0);
        check_symbol(8'h41, "After reset: decode A");
        bit_valid = 0;
        @(posedge clk); #1;

        // Test 14: Decode sequence D E F (1101 1110 11110)
        // D: 1101
        send_bit(1'b1); check_no_symbol("DEF: D b1");
        send_bit(1'b1); check_no_symbol("DEF: D b2");
        send_bit(1'b0); check_no_symbol("DEF: D b3");
        send_bit(1'b1); check_symbol(8'h44, "DEF: D");
        // E: 1110
        send_bit(1'b1); check_no_symbol("DEF: E b1");
        send_bit(1'b1); check_no_symbol("DEF: E b2");
        send_bit(1'b1); check_no_symbol("DEF: E b3");
        send_bit(1'b0); check_symbol(8'h45, "DEF: E");
        // F: 11110
        send_bit(1'b1); check_no_symbol("DEF: F b1");
        send_bit(1'b1); check_no_symbol("DEF: F b2");
        send_bit(1'b1); check_no_symbol("DEF: F b3");
        send_bit(1'b1); check_no_symbol("DEF: F b4");
        send_bit(1'b0); check_symbol(8'h46, "DEF: F");
        bit_valid = 0;
        @(posedge clk); #1;

        // Test 15: Decode H G (111111 111110)
        send_bit(1'b1); check_no_symbol("HG: H b1");
        send_bit(1'b1); check_no_symbol("HG: H b2");
        send_bit(1'b1); check_no_symbol("HG: H b3");
        send_bit(1'b1); check_no_symbol("HG: H b4");
        send_bit(1'b1); check_no_symbol("HG: H b5");
        send_bit(1'b1); check_symbol(8'h48, "HG: H");
        send_bit(1'b1); check_no_symbol("HG: G b1");
        send_bit(1'b1); check_no_symbol("HG: G b2");
        send_bit(1'b1); check_no_symbol("HG: G b3");
        send_bit(1'b1); check_no_symbol("HG: G b4");
        send_bit(1'b1); check_no_symbol("HG: G b5");
        send_bit(1'b0); check_symbol(8'h47, "HG: G");
        bit_valid = 0;
        @(posedge clk); #1;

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
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
