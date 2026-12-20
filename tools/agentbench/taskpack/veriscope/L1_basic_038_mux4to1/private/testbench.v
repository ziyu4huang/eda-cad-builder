`timescale 1ns/1ps

module tb_mux4to1;
    reg a;
    reg b;
    reg c;
    reg d;
    reg [1:0] sel;
    wire y;

    // Instantiate the module under test
    mux4to1 uut (

        .a(a),
        .b(b),
        .c(c),
        .d(d),
        .sel(sel),
        .y(y)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing mux4to1...");

        // Test 1
        a = 1'b0; b = 1'b0; c = 1'b0; d = 1'b0; sel = 2'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        a = 1'b1; b = 1'b0; c = 1'b0; d = 1'b0; sel = 2'h0; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        a = 1'b0; b = 1'b1; c = 1'b0; d = 1'b0; sel = 2'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        a = 1'b1; b = 1'b1; c = 1'b0; d = 1'b0; sel = 2'h0; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        a = 1'b0; b = 1'b0; c = 1'b1; d = 1'b0; sel = 2'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        a = 1'b1; b = 1'b0; c = 1'b1; d = 1'b0; sel = 2'h0; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        a = 1'b0; b = 1'b1; c = 1'b1; d = 1'b0; sel = 2'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        a = 1'b1; b = 1'b1; c = 1'b1; d = 1'b0; sel = 2'h0; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        a = 1'b0; b = 1'b0; c = 1'b0; d = 1'b1; sel = 2'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        a = 1'b1; b = 1'b0; c = 1'b0; d = 1'b1; sel = 2'h0; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        a = 1'b0; b = 1'b1; c = 1'b0; d = 1'b1; sel = 2'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        a = 1'b1; b = 1'b1; c = 1'b0; d = 1'b1; sel = 2'h0; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        a = 1'b0; b = 1'b0; c = 1'b1; d = 1'b1; sel = 2'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        a = 1'b1; b = 1'b0; c = 1'b1; d = 1'b1; sel = 2'h0; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        a = 1'b0; b = 1'b1; c = 1'b1; d = 1'b1; sel = 2'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        a = 1'b1; b = 1'b1; c = 1'b1; d = 1'b1; sel = 2'h0; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        a = 1'b0; b = 1'b0; c = 1'b0; d = 1'b0; sel = 2'h1; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        a = 1'b1; b = 1'b0; c = 1'b0; d = 1'b0; sel = 2'h1; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        a = 1'b0; b = 1'b1; c = 1'b0; d = 1'b0; sel = 2'h1; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        a = 1'b1; b = 1'b1; c = 1'b0; d = 1'b0; sel = 2'h1; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        a = 1'b0; b = 1'b0; c = 1'b1; d = 1'b0; sel = 2'h1; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        a = 1'b1; b = 1'b0; c = 1'b1; d = 1'b0; sel = 2'h1; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        a = 1'b0; b = 1'b1; c = 1'b1; d = 1'b0; sel = 2'h1; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        a = 1'b1; b = 1'b1; c = 1'b1; d = 1'b0; sel = 2'h1; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        a = 1'b0; b = 1'b0; c = 1'b0; d = 1'b1; sel = 2'h1; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        a = 1'b1; b = 1'b0; c = 1'b0; d = 1'b1; sel = 2'h1; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        a = 1'b0; b = 1'b1; c = 1'b0; d = 1'b1; sel = 2'h1; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        a = 1'b1; b = 1'b1; c = 1'b0; d = 1'b1; sel = 2'h1; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        a = 1'b0; b = 1'b0; c = 1'b1; d = 1'b1; sel = 2'h1; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        a = 1'b1; b = 1'b0; c = 1'b1; d = 1'b1; sel = 2'h1; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        a = 1'b0; b = 1'b1; c = 1'b1; d = 1'b1; sel = 2'h1; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        a = 1'b1; b = 1'b1; c = 1'b1; d = 1'b1; sel = 2'h1; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        a = 1'b0; b = 1'b0; c = 1'b0; d = 1'b0; sel = 2'h2; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        a = 1'b1; b = 1'b0; c = 1'b0; d = 1'b0; sel = 2'h2; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        a = 1'b0; b = 1'b1; c = 1'b0; d = 1'b0; sel = 2'h2; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        a = 1'b1; b = 1'b1; c = 1'b0; d = 1'b0; sel = 2'h2; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        a = 1'b0; b = 1'b0; c = 1'b1; d = 1'b0; sel = 2'h2; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        a = 1'b1; b = 1'b0; c = 1'b1; d = 1'b0; sel = 2'h2; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        a = 1'b0; b = 1'b1; c = 1'b1; d = 1'b0; sel = 2'h2; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        a = 1'b1; b = 1'b1; c = 1'b1; d = 1'b0; sel = 2'h2; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        a = 1'b0; b = 1'b0; c = 1'b0; d = 1'b1; sel = 2'h2; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        a = 1'b1; b = 1'b0; c = 1'b0; d = 1'b1; sel = 2'h2; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        a = 1'b0; b = 1'b1; c = 1'b0; d = 1'b1; sel = 2'h2; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        a = 1'b1; b = 1'b1; c = 1'b0; d = 1'b1; sel = 2'h2; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        a = 1'b0; b = 1'b0; c = 1'b1; d = 1'b1; sel = 2'h2; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        a = 1'b1; b = 1'b0; c = 1'b1; d = 1'b1; sel = 2'h2; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        a = 1'b0; b = 1'b1; c = 1'b1; d = 1'b1; sel = 2'h2; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        a = 1'b1; b = 1'b1; c = 1'b1; d = 1'b1; sel = 2'h2; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        a = 1'b0; b = 1'b0; c = 1'b0; d = 1'b0; sel = 2'h3; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        a = 1'b1; b = 1'b0; c = 1'b0; d = 1'b0; sel = 2'h3; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        a = 1'b0; b = 1'b1; c = 1'b0; d = 1'b0; sel = 2'h3; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        a = 1'b1; b = 1'b1; c = 1'b0; d = 1'b0; sel = 2'h3; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 52");
        end
        // Test 53
        a = 1'b0; b = 1'b0; c = 1'b1; d = 1'b0; sel = 2'h3; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 53");
        end
        // Test 54
        a = 1'b1; b = 1'b0; c = 1'b1; d = 1'b0; sel = 2'h3; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 54");
        end
        // Test 55
        a = 1'b0; b = 1'b1; c = 1'b1; d = 1'b0; sel = 2'h3; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 55");
        end
        // Test 56
        a = 1'b1; b = 1'b1; c = 1'b1; d = 1'b0; sel = 2'h3; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 56");
        end
        // Test 57
        a = 1'b0; b = 1'b0; c = 1'b0; d = 1'b1; sel = 2'h3; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 57");
        end
        // Test 58
        a = 1'b1; b = 1'b0; c = 1'b0; d = 1'b1; sel = 2'h3; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 58");
        end
        // Test 59
        a = 1'b0; b = 1'b1; c = 1'b0; d = 1'b1; sel = 2'h3; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 59");
        end
        // Test 60
        a = 1'b1; b = 1'b1; c = 1'b0; d = 1'b1; sel = 2'h3; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 60");
        end
        // Test 61
        a = 1'b0; b = 1'b0; c = 1'b1; d = 1'b1; sel = 2'h3; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 61");
        end
        // Test 62
        a = 1'b1; b = 1'b0; c = 1'b1; d = 1'b1; sel = 2'h3; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 62");
        end
        // Test 63
        a = 1'b0; b = 1'b1; c = 1'b1; d = 1'b1; sel = 2'h3; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 63");
        end
        // Test 64
        a = 1'b1; b = 1'b1; c = 1'b1; d = 1'b1; sel = 2'h3; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 64");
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
