`timescale 1ns/1ps

module tb_bit_scatter;
    reg [3:0] data;
    reg [7:0] mask;
    wire [7:0] result;

    // Instantiate the module under test
    bit_scatter uut (
        .data(data),
        .mask(mask),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing bit_scatter...");

        // Test 1: data=4'b1010, mask=8'b10100101 -> result=8'b10000100
        // positions 0,2,5,7: data[0]=0, data[1]=1, data[2]=0, data[3]=1
        data = 4'b1010; mask = 8'b10100101; #10;
        if (result === 8'b10000100) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: data=1010, mask=10100101, expected result=10000100, got result=%b", result);
        end

        // Test 2: data=4'b1111, mask=8'b00001111 -> result=8'b00001111
        data = 4'b1111; mask = 8'b00001111; #10;
        if (result === 8'b00001111) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: data=1111, mask=00001111, expected result=00001111, got result=%b", result);
        end

        // Test 3: data=4'b0001, mask=8'b10000000 -> result=8'b10000000
        data = 4'b0001; mask = 8'b10000000; #10;
        if (result === 8'b10000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: data=0001, mask=10000000, expected result=10000000, got result=%b", result);
        end

        // Test 4: data=4'b0000, mask=8'b11111111 -> result=8'b00000000
        data = 4'b0000; mask = 8'b11111111; #10;
        if (result === 8'b00000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: data=0000, mask=11111111, expected result=00000000, got result=%b", result);
        end

        // Test 5: data=4'b1111, mask=8'b00000000 -> result=8'b00000000 (no mask bits)
        data = 4'b1111; mask = 8'b00000000; #10;
        if (result === 8'b00000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: data=1111, mask=00000000, expected result=00000000, got result=%b", result);
        end

        // Test 6: data=4'b1111, mask=8'b11111111 -> result=8'b00001111
        // 8 mask bits but only 4 data bits; positions 0-3 get data, 4-7 get 0
        data = 4'b1111; mask = 8'b11111111; #10;
        if (result === 8'b00001111) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: data=1111, mask=11111111, expected result=00001111, got result=%b", result);
        end

        // Test 7: data=4'b0101, mask=8'b11110000 -> result=8'b01010000
        // positions 4,5,6,7: data[0]=1, data[1]=0, data[2]=1, data[3]=0
        data = 4'b0101; mask = 8'b11110000; #10;
        if (result === 8'b01010000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: data=0101, mask=11110000, expected result=01010000, got result=%b", result);
        end

        // Test 8: data=4'b1001, mask=8'b01010101 -> result=8'b01000001
        // positions 0,2,4,6: data[0]=1, data[1]=0, data[2]=0, data[3]=1
        data = 4'b1001; mask = 8'b01010101; #10;
        if (result === 8'b01000001) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: data=1001, mask=01010101, expected result=01000001, got result=%b", result);
        end

        // Test 9: data=4'b0011, mask=8'b10101010 -> result=8'b00001010
        // positions 1,3,5,7: data[0]=1, data[1]=1, data[2]=0, data[3]=0
        data = 4'b0011; mask = 8'b10101010; #10;
        if (result === 8'b00001010) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: data=0011, mask=10101010, expected result=00001010, got result=%b", result);
        end

        // Test 10: data=4'b0001, mask=8'b00000001 -> result=8'b00000001
        // 1 mask bit at position 0: data[0]=1
        data = 4'b0001; mask = 8'b00000001; #10;
        if (result === 8'b00000001) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: data=0001, mask=00000001, expected result=00000001, got result=%b", result);
        end

        // Test 11: data=4'b0010, mask=8'b00000001 -> result=8'b00000000
        // 1 mask bit at position 0: data[0]=0
        data = 4'b0010; mask = 8'b00000001; #10;
        if (result === 8'b00000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: data=0010, mask=00000001, expected result=00000000, got result=%b", result);
        end

        // Test 12: data=4'b1100, mask=8'b00110000 -> result=8'b00000000
        // positions 4,5: data[0]=0, data[1]=0
        data = 4'b1100; mask = 8'b00110000; #10;
        if (result === 8'b00000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: data=1100, mask=00110000, expected result=00000000, got result=%b", result);
        end

        // Test 13: data=4'b1111, mask=8'b10000001 -> result=8'b10000001
        // positions 0,7: data[0]=1, data[1]=1
        data = 4'b1111; mask = 8'b10000001; #10;
        if (result === 8'b10000001) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: data=1111, mask=10000001, expected result=10000001, got result=%b", result);
        end

        // Test 14: data=4'b0110, mask=8'b00100100 -> result=8'b00100000
        // positions 2,5: data[0]=0, data[1]=1
        data = 4'b0110; mask = 8'b00100100; #10;
        if (result === 8'b00100000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: data=0110, mask=00100100, expected result=00100000, got result=%b", result);
        end

        // Test 15: data=4'b1010, mask=8'b11000011 -> result=8'b10000010
        // positions 0,1,6,7: data[0]=0, data[1]=1, data[2]=0, data[3]=1
        data = 4'b1010; mask = 8'b11000011; #10;
        if (result === 8'b10000010) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: data=1010, mask=11000011, expected result=10000010, got result=%b", result);
        end

        // Test 16: data=4'b0111, mask=8'b00010010 -> result=8'b00010010
        // positions 1,4: data[0]=1, data[1]=1
        data = 4'b0111; mask = 8'b00010010; #10;
        if (result === 8'b00010010) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: data=0111, mask=00010010, expected result=00010010, got result=%b", result);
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
