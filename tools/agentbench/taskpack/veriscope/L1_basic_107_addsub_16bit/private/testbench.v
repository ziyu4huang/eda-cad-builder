`timescale 1ns/1ps

module tb_addsub_16bit;
    reg [15:0] a;
    reg [15:0] b;
    reg sub;
    wire [15:0] result;
    wire cout;

    // Instantiate the module under test
    addsub_16bit uut (
        .a(a),
        .b(b),
        .sub(sub),
        .result(result),
        .cout(cout)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing addsub_16bit...");

        // === Addition tests (sub=0) ===

        // Test 1: 0 + 0 = 0, cout=0
        a = 16'h0000; b = 16'h0000; sub = 1'b0; #10;
        if ({cout, result} === {1'b0, 16'h0000}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: 0+0, expected {0,0000}, got {%b,%h}", cout, result);
        end

        // Test 2: 1 + 1 = 2, cout=0
        a = 16'h0001; b = 16'h0001; sub = 1'b0; #10;
        if ({cout, result} === {1'b0, 16'h0002}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: 1+1, expected {0,0002}, got {%b,%h}", cout, result);
        end

        // Test 3: FFFF + 1 = overflow, cout=1, result=0000
        a = 16'hFFFF; b = 16'h0001; sub = 1'b0; #10;
        if ({cout, result} === {1'b1, 16'h0000}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: FFFF+1, expected {1,0000}, got {%b,%h}", cout, result);
        end

        // Test 4: FFFF + FFFF = 1FFFE, cout=1, result=FFFE
        a = 16'hFFFF; b = 16'hFFFF; sub = 1'b0; #10;
        if ({cout, result} === {1'b1, 16'hFFFE}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: FFFF+FFFF, expected {1,FFFE}, got {%b,%h}", cout, result);
        end

        // Test 5: 8000 + 8000 = 10000, cout=1, result=0000
        a = 16'h8000; b = 16'h8000; sub = 1'b0; #10;
        if ({cout, result} === {1'b1, 16'h0000}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: 8000+8000, expected {1,0000}, got {%b,%h}", cout, result);
        end

        // Test 6: 1234 + 5678 = 68AC, cout=0
        a = 16'h1234; b = 16'h5678; sub = 1'b0; #10;
        if ({cout, result} === {1'b0, 16'h68AC}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: 1234+5678, expected {0,68AC}, got {%b,%h}", cout, result);
        end

        // Test 7: ABCD + 5433 = 10000, cout=1, result=0000
        a = 16'hABCD; b = 16'h5433; sub = 1'b0; #10;
        if ({cout, result} === {1'b1, 16'h0000}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: ABCD+5433, expected {1,0000}, got {%b,%h}", cout, result);
        end

        // Test 8: 7FFF + 0001 = 8000, cout=0
        a = 16'h7FFF; b = 16'h0001; sub = 1'b0; #10;
        if ({cout, result} === {1'b0, 16'h8000}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: 7FFF+0001, expected {0,8000}, got {%b,%h}", cout, result);
        end

        // === Subtraction tests (sub=1) ===

        // Test 9: 5 - 3 = 2, cout=1 (no borrow)
        a = 16'h0005; b = 16'h0003; sub = 1'b1; #10;
        if ({cout, result} === {1'b1, 16'h0002}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: 5-3, expected {1,0002}, got {%b,%h}", cout, result);
        end

        // Test 10: 0 - 1 = FFFF, cout=0 (borrow)
        a = 16'h0000; b = 16'h0001; sub = 1'b1; #10;
        if ({cout, result} === {1'b0, 16'hFFFF}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: 0-1, expected {0,FFFF}, got {%b,%h}", cout, result);
        end

        // Test 11: equal values: 1234 - 1234 = 0, cout=1
        a = 16'h1234; b = 16'h1234; sub = 1'b1; #10;
        if ({cout, result} === {1'b1, 16'h0000}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: 1234-1234, expected {1,0000}, got {%b,%h}", cout, result);
        end

        // Test 12: FFFF - FFFF = 0, cout=1
        a = 16'hFFFF; b = 16'hFFFF; sub = 1'b1; #10;
        if ({cout, result} === {1'b1, 16'h0000}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: FFFF-FFFF, expected {1,0000}, got {%b,%h}", cout, result);
        end

        // Test 13: 0000 - 0000 = 0, cout=1
        a = 16'h0000; b = 16'h0000; sub = 1'b1; #10;
        if ({cout, result} === {1'b1, 16'h0000}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: 0-0, expected {1,0000}, got {%b,%h}", cout, result);
        end

        // Test 14: 8000 - 0001 = 7FFF, cout=1
        a = 16'h8000; b = 16'h0001; sub = 1'b1; #10;
        if ({cout, result} === {1'b1, 16'h7FFF}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: 8000-0001, expected {1,7FFF}, got {%b,%h}", cout, result);
        end

        // Test 15: 0001 - 8000 = 8001, cout=0 (borrow)
        a = 16'h0001; b = 16'h8000; sub = 1'b1; #10;
        if ({cout, result} === {1'b0, 16'h8001}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: 0001-8000, expected {0,8001}, got {%b,%h}", cout, result);
        end

        // Test 16: ABCD - 1234 = 9999, cout=1
        a = 16'hABCD; b = 16'h1234; sub = 1'b1; #10;
        if ({cout, result} === {1'b1, 16'h9999}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: ABCD-1234, expected {1,9999}, got {%b,%h}", cout, result);
        end

        // Test 17: random add: C350 + 2710 = EA60, cout=0
        a = 16'hC350; b = 16'h2710; sub = 1'b0; #10;
        if ({cout, result} === {1'b0, 16'hEA60}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: C350+2710, expected {0,EA60}, got {%b,%h}", cout, result);
        end

        // Test 18: random sub: 2710 - C350 = 63C0, cout=0 (borrow)
        a = 16'h2710; b = 16'hC350; sub = 1'b1; #10;
        if ({cout, result} === {1'b0, 16'h63C0}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: 2710-C350, expected {0,63C0}, got {%b,%h}", cout, result);
        end

        // Test 19: add with carry propagation: 00FF + 0001 = 0100, cout=0
        a = 16'h00FF; b = 16'h0001; sub = 1'b0; #10;
        if ({cout, result} === {1'b0, 16'h0100}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: 00FF+0001, expected {0,0100}, got {%b,%h}", cout, result);
        end

        // Test 20: sub large from small: 0100 - FF00 = 0200, cout=0 (borrow)
        a = 16'h0100; b = 16'hFF00; sub = 1'b1; #10;
        if ({cout, result} === {1'b0, 16'h0200}) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: 0100-FF00, expected {0,0200}, got {%b,%h}", cout, result);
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
