`timescale 1ns/1ps

module tb_twos_comp_16;
    reg [15:0] in;
    wire [15:0] out;

    // Instantiate the module under test
    twos_comp_16 uut (
        .in(in),
        .out(out)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing twos_comp_16...");

        // Test 1: 0 -> 0
        in = 16'h0000; #10;
        if ((out === 16'h0000)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: in=0x%04h, expected out=0x0000, got out=0x%04h", in, out);
        end

        // Test 2: 1 -> 0xFFFF
        in = 16'h0001; #10;
        if ((out === 16'hFFFF)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: in=0x%04h, expected out=0xFFFF, got out=0x%04h", in, out);
        end

        // Test 3: 0xFFFF -> 1
        in = 16'hFFFF; #10;
        if ((out === 16'h0001)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: in=0x%04h, expected out=0x0001, got out=0x%04h", in, out);
        end

        // Test 4: 0x7FFF -> 0x8001
        in = 16'h7FFF; #10;
        if ((out === 16'h8001)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: in=0x%04h, expected out=0x8001, got out=0x%04h", in, out);
        end

        // Test 5: 0x8000 -> 0x8000 (overflow case)
        in = 16'h8000; #10;
        if ((out === 16'h8000)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: in=0x%04h, expected out=0x8000, got out=0x%04h", in, out);
        end

        // Test 6: 0x0100 -> 0xFF00
        in = 16'h0100; #10;
        if ((out === 16'hFF00)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: in=0x%04h, expected out=0xFF00, got out=0x%04h", in, out);
        end

        // Test 7: 2 -> 0xFFFE
        in = 16'h0002; #10;
        if ((out === 16'hFFFE)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: in=0x%04h, expected out=0xFFFE, got out=0x%04h", in, out);
        end

        // Test 8: 0xFFFE -> 2
        in = 16'hFFFE; #10;
        if ((out === 16'h0002)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: in=0x%04h, expected out=0x0002, got out=0x%04h", in, out);
        end

        // Test 9: 0x00FF -> 0xFF01
        in = 16'h00FF; #10;
        if ((out === 16'hFF01)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: in=0x%04h, expected out=0xFF01, got out=0x%04h", in, out);
        end

        // Test 10: 0xFF00 -> 0x0100
        in = 16'hFF00; #10;
        if ((out === 16'h0100)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: in=0x%04h, expected out=0x0100, got out=0x%04h", in, out);
        end

        // Test 11: 0x1234 -> 0xEDCC
        in = 16'h1234; #10;
        if ((out === 16'hEDCC)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: in=0x%04h, expected out=0xEDCC, got out=0x%04h", in, out);
        end

        // Test 12: 0xABCD -> 0x5433
        in = 16'hABCD; #10;
        if ((out === 16'h5433)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: in=0x%04h, expected out=0x5433, got out=0x%04h", in, out);
        end

        // Test 13: 0x5555 -> 0xAAAB
        in = 16'h5555; #10;
        if ((out === 16'hAAAB)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: in=0x%04h, expected out=0xAAAB, got out=0x%04h", in, out);
        end

        // Test 14: 0xAAAA -> 0x5556
        in = 16'hAAAA; #10;
        if ((out === 16'h5556)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: in=0x%04h, expected out=0x5556, got out=0x%04h", in, out);
        end

        // Test 15: 0x0010 -> 0xFFF0
        in = 16'h0010; #10;
        if ((out === 16'hFFF0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: in=0x%04h, expected out=0xFFF0, got out=0x%04h", in, out);
        end

        // Test 16: 0x8001 -> 0x7FFF
        in = 16'h8001; #10;
        if ((out === 16'h7FFF)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: in=0x%04h, expected out=0x7FFF, got out=0x%04h", in, out);
        end

        // Test 17: 0x4000 -> 0xC000
        in = 16'h4000; #10;
        if ((out === 16'hC000)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: in=0x%04h, expected out=0xC000, got out=0x%04h", in, out);
        end

        // Test 18: 0xC000 -> 0x4000
        in = 16'hC000; #10;
        if ((out === 16'h4000)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: in=0x%04h, expected out=0x4000, got out=0x%04h", in, out);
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
