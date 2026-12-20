`timescale 1ns/1ps

module tb_mult2x2;
    reg [1:0] a;
    reg [1:0] b;
    wire [3:0] product;

    // Instantiate the module under test
    mult2x2 uut (

        .a(a),
        .b(b),
        .product(product)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing mult2x2...");

        // Test 1
        a = 2'h0; b = 2'h0; #10;
        if ((product === 4'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        a = 2'h1; b = 2'h0; #10;
        if ((product === 4'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        a = 2'h2; b = 2'h0; #10;
        if ((product === 4'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        a = 2'h3; b = 2'h0; #10;
        if ((product === 4'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        a = 2'h0; b = 2'h1; #10;
        if ((product === 4'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        a = 2'h1; b = 2'h1; #10;
        if ((product === 4'h1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        a = 2'h2; b = 2'h1; #10;
        if ((product === 4'h2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        a = 2'h3; b = 2'h1; #10;
        if ((product === 4'h3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        a = 2'h0; b = 2'h2; #10;
        if ((product === 4'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        a = 2'h1; b = 2'h2; #10;
        if ((product === 4'h2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        a = 2'h2; b = 2'h2; #10;
        if ((product === 4'h4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        a = 2'h3; b = 2'h2; #10;
        if ((product === 4'h6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        a = 2'h0; b = 2'h3; #10;
        if ((product === 4'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        a = 2'h1; b = 2'h3; #10;
        if ((product === 4'h3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        a = 2'h2; b = 2'h3; #10;
        if ((product === 4'h6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        a = 2'h3; b = 2'h3; #10;
        if ((product === 4'h9)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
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
