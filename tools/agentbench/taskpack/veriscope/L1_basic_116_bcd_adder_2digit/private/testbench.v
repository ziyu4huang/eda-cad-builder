`timescale 1ns/1ps

module tb_bcd_adder_2digit;
    reg [7:0] a;
    reg [7:0] b;
    wire [7:0] sum;
    wire cout;

    // Instantiate the module under test
    bcd_adder_2digit uut (
        .a(a),
        .b(b),
        .sum(sum),
        .cout(cout)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing bcd_adder_2digit...");

        // Test 1: 00 + 00 = 00, cout=0
        a = 8'h00; b = 8'h00; #10;
        if ((sum === 8'h00) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: a=%h b=%h sum=%h cout=%b (expected sum=00 cout=0)", a, b, sum, cout);
        end
        // Test 2: 01 + 01 = 02, cout=0
        a = 8'h01; b = 8'h01; #10;
        if ((sum === 8'h02) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: a=%h b=%h sum=%h cout=%b (expected sum=02 cout=0)", a, b, sum, cout);
        end
        // Test 3: 09 + 01 = 10, cout=0
        a = 8'h09; b = 8'h01; #10;
        if ((sum === 8'h10) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: a=%h b=%h sum=%h cout=%b (expected sum=10 cout=0)", a, b, sum, cout);
        end
        // Test 4: 25 + 47 = 72, cout=0
        a = 8'h25; b = 8'h47; #10;
        if ((sum === 8'h72) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: a=%h b=%h sum=%h cout=%b (expected sum=72 cout=0)", a, b, sum, cout);
        end
        // Test 5: 99 + 01 = 00, cout=1
        a = 8'h99; b = 8'h01; #10;
        if ((sum === 8'h00) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: a=%h b=%h sum=%h cout=%b (expected sum=00 cout=1)", a, b, sum, cout);
        end
        // Test 6: 99 + 99 = 98, cout=1
        a = 8'h99; b = 8'h99; #10;
        if ((sum === 8'h98) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: a=%h b=%h sum=%h cout=%b (expected sum=98 cout=1)", a, b, sum, cout);
        end
        // Test 7: 50 + 50 = 00, cout=1
        a = 8'h50; b = 8'h50; #10;
        if ((sum === 8'h00) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: a=%h b=%h sum=%h cout=%b (expected sum=00 cout=1)", a, b, sum, cout);
        end
        // Test 8: 48 + 37 = 85, cout=0
        a = 8'h48; b = 8'h37; #10;
        if ((sum === 8'h85) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: a=%h b=%h sum=%h cout=%b (expected sum=85 cout=0)", a, b, sum, cout);
        end
        // Test 9: 91 + 19 = 10, cout=1
        a = 8'h91; b = 8'h19; #10;
        if ((sum === 8'h10) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: a=%h b=%h sum=%h cout=%b (expected sum=10 cout=1)", a, b, sum, cout);
        end
        // Test 10: 10 + 10 = 20, cout=0
        a = 8'h10; b = 8'h10; #10;
        if ((sum === 8'h20) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: a=%h b=%h sum=%h cout=%b (expected sum=20 cout=0)", a, b, sum, cout);
        end
        // Test 11: 05 + 05 = 10, cout=0
        a = 8'h05; b = 8'h05; #10;
        if ((sum === 8'h10) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: a=%h b=%h sum=%h cout=%b (expected sum=10 cout=0)", a, b, sum, cout);
        end
        // Test 12: 73 + 28 = 01, cout=1 (73+28=101)
        a = 8'h73; b = 8'h28; #10;
        if ((sum === 8'h01) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: a=%h b=%h sum=%h cout=%b (expected sum=01 cout=1)", a, b, sum, cout);
        end
        // Test 13: 36 + 45 = 81, cout=0
        a = 8'h36; b = 8'h45; #10;
        if ((sum === 8'h81) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: a=%h b=%h sum=%h cout=%b (expected sum=81 cout=0)", a, b, sum, cout);
        end
        // Test 14: 55 + 55 = 10, cout=1 (55+55=110)
        a = 8'h55; b = 8'h55; #10;
        if ((sum === 8'h10) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: a=%h b=%h sum=%h cout=%b (expected sum=10 cout=1)", a, b, sum, cout);
        end
        // Test 15: 12 + 34 = 46, cout=0
        a = 8'h12; b = 8'h34; #10;
        if ((sum === 8'h46) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: a=%h b=%h sum=%h cout=%b (expected sum=46 cout=0)", a, b, sum, cout);
        end
        // Test 16: 89 + 11 = 00, cout=1 (89+11=100)
        a = 8'h89; b = 8'h11; #10;
        if ((sum === 8'h00) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: a=%h b=%h sum=%h cout=%b (expected sum=00 cout=1)", a, b, sum, cout);
        end
        // Test 17: 44 + 44 = 88, cout=0
        a = 8'h44; b = 8'h44; #10;
        if ((sum === 8'h88) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: a=%h b=%h sum=%h cout=%b (expected sum=88 cout=0)", a, b, sum, cout);
        end
        // Test 18: 67 + 89 = 56, cout=1 (67+89=156)
        a = 8'h67; b = 8'h89; #10;
        if ((sum === 8'h56) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: a=%h b=%h sum=%h cout=%b (expected sum=56 cout=1)", a, b, sum, cout);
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
