`timescale 1ns/1ps

module tb_bit_interleave;
    reg [7:0] a;
    reg [7:0] b;
    wire [15:0] result;

    // Instantiate the module under test
    bit_interleave uut (
        .a(a),
        .b(b),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing bit_interleave...");

        // Test 1: a=FF, b=00 -> AAAA
        a = 8'hFF; b = 8'h00; #10;
        if (result === 16'hAAAA) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: a=%h b=%h result=%h (expected AAAA)", a, b, result);
        end
        // Test 2: a=00, b=FF -> 5555
        a = 8'h00; b = 8'hFF; #10;
        if (result === 16'h5555) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: a=%h b=%h result=%h (expected 5555)", a, b, result);
        end
        // Test 3: a=FF, b=FF -> FFFF
        a = 8'hFF; b = 8'hFF; #10;
        if (result === 16'hFFFF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: a=%h b=%h result=%h (expected FFFF)", a, b, result);
        end
        // Test 4: a=00, b=00 -> 0000
        a = 8'h00; b = 8'h00; #10;
        if (result === 16'h0000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: a=%h b=%h result=%h (expected 0000)", a, b, result);
        end
        // Test 5: a=0F, b=F0 -> 55AA
        a = 8'h0F; b = 8'hF0; #10;
        if (result === 16'h55AA) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: a=%h b=%h result=%h (expected 55AA)", a, b, result);
        end
        // Test 6: a=F0, b=0F -> AA55
        a = 8'hF0; b = 8'h0F; #10;
        if (result === 16'hAA55) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: a=%h b=%h result=%h (expected AA55)", a, b, result);
        end
        // Test 7: a=AA, b=55 -> 9999
        a = 8'hAA; b = 8'h55; #10;
        if (result === 16'h9999) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: a=%h b=%h result=%h (expected 9999)", a, b, result);
        end
        // Test 8: a=55, b=AA -> 6666
        a = 8'h55; b = 8'hAA; #10;
        if (result === 16'h6666) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: a=%h b=%h result=%h (expected 6666)", a, b, result);
        end
        // Test 9: a=01, b=00 -> 0002
        a = 8'h01; b = 8'h00; #10;
        if (result === 16'h0002) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: a=%h b=%h result=%h (expected 0002)", a, b, result);
        end
        // Test 10: a=00, b=01 -> 0001
        a = 8'h00; b = 8'h01; #10;
        if (result === 16'h0001) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: a=%h b=%h result=%h (expected 0001)", a, b, result);
        end
        // Test 11: a=80, b=00 -> 8000
        a = 8'h80; b = 8'h00; #10;
        if (result === 16'h8000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: a=%h b=%h result=%h (expected 8000)", a, b, result);
        end
        // Test 12: a=00, b=80 -> 4000
        a = 8'h00; b = 8'h80; #10;
        if (result === 16'h4000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: a=%h b=%h result=%h (expected 4000)", a, b, result);
        end
        // Test 13: a=12, b=34 -> 0718
        // a=00010010, b=00110100
        // {0,0, 0,0, 0,1, 1,1, 0,0, 0,1, 1,0, 0,0} = 0000_0111_0001_1000 = 0x0718
        a = 8'h12; b = 8'h34; #10;
        if (result === 16'h0718) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: a=%h b=%h result=%h (expected 0718)", a, b, result);
        end
        // Test 14: a=C3, b=3C -> A55A
        // a=11000011, b=00111100
        // {1,0, 1,0, 0,1, 0,1, 0,1, 0,1, 1,0, 1,0} = 1010_0101_0101_1010 = 0xA55A
        a = 8'hC3; b = 8'h3C; #10;
        if (result === 16'hA55A) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: a=%h b=%h result=%h (expected A55A)", a, b, result);
        end
        // Test 15: a=E7, b=18 -> C3C3
        // a=11100111, b=00011000
        // {1,0, 1,0, 1,0, 0,0, 0,1, 1,1, 1,0, 1,0} = wait...
        // a[7]=1,b[7]=0, a[6]=1,b[6]=0, a[5]=1,b[5]=0, a[4]=0,b[4]=1
        // a[3]=0,b[3]=1, a[2]=1,b[2]=0, a[1]=1,b[1]=0, a[0]=1,b[0]=0
        // {1,0,1,0,1,0,0,1, 0,1,1,0,1,0,1,0} = 1010_1001_0110_1010 = 0xA96A
        a = 8'hE7; b = 8'h18; #10;
        if (result === 16'hA96A) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: a=%h b=%h result=%h (expected A96A)", a, b, result);
        end
        // Test 16: a=81, b=42 -> 8814
        // a=10000001, b=01000010
        // a[7]=1,b[7]=0, a[6]=0,b[6]=1, a[5]=0,b[5]=0, a[4]=0,b[4]=0
        // a[3]=0,b[3]=0, a[2]=0,b[2]=0, a[1]=0,b[1]=1, a[0]=1,b[0]=0
        // {1,0,0,1,0,0,0,0, 0,0,0,0,0,1,1,0} = 1001_0000_0000_0110 = 0x9006
        a = 8'h81; b = 8'h42; #10;
        if (result === 16'h9006) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: a=%h b=%h result=%h (expected 9006)", a, b, result);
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
