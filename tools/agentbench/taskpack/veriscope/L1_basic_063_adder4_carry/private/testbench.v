`timescale 1ns/1ps

module tb_adder4_carry;
    reg [3:0] a;
    reg [3:0] b;
    reg cin;
    wire [3:0] sum;
    wire cout;

    // Instantiate the module under test
    adder4_carry uut (

        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing adder4_carry...");

        // Test 1
        a = 4'h0; b = 4'h0; cin = 1'b0; #10;
        if ((sum === 4'h0) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        a = 4'h0; b = 4'h2; cin = 1'b0; #10;
        if ((sum === 4'h2) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        a = 4'h0; b = 4'h2; cin = 1'b1; #10;
        if ((sum === 4'h3) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        a = 4'h0; b = 4'hb; cin = 1'b1; #10;
        if ((sum === 4'hc) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        a = 4'h0; b = 4'hd; cin = 1'b0; #10;
        if ((sum === 4'hd) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        a = 4'h0; b = 4'he; cin = 1'b1; #10;
        if ((sum === 4'hf) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        a = 4'h1; b = 4'h5; cin = 1'b0; #10;
        if ((sum === 4'h6) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        a = 4'h1; b = 4'hd; cin = 1'b0; #10;
        if ((sum === 4'he) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        a = 4'h1; b = 4'hf; cin = 1'b1; #10;
        if ((sum === 4'h1) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        a = 4'h2; b = 4'h4; cin = 1'b1; #10;
        if ((sum === 4'h7) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        a = 4'h2; b = 4'ha; cin = 1'b1; #10;
        if ((sum === 4'hd) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        a = 4'h2; b = 4'hc; cin = 1'b0; #10;
        if ((sum === 4'he) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        a = 4'h2; b = 4'hf; cin = 1'b1; #10;
        if ((sum === 4'h2) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        a = 4'h3; b = 4'h0; cin = 1'b0; #10;
        if ((sum === 4'h3) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        a = 4'h3; b = 4'h9; cin = 1'b0; #10;
        if ((sum === 4'hc) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        a = 4'h3; b = 4'hf; cin = 1'b0; #10;
        if ((sum === 4'h2) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        a = 4'h4; b = 4'h3; cin = 1'b1; #10;
        if ((sum === 4'h8) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        a = 4'h4; b = 4'h7; cin = 1'b1; #10;
        if ((sum === 4'hc) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        a = 4'h4; b = 4'hd; cin = 1'b1; #10;
        if ((sum === 4'h2) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        a = 4'h4; b = 4'he; cin = 1'b1; #10;
        if ((sum === 4'h3) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        a = 4'h5; b = 4'h1; cin = 1'b1; #10;
        if ((sum === 4'h7) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        a = 4'h5; b = 4'h4; cin = 1'b0; #10;
        if ((sum === 4'h9) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        a = 4'h5; b = 4'h6; cin = 1'b0; #10;
        if ((sum === 4'hb) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        a = 4'h5; b = 4'ha; cin = 1'b0; #10;
        if ((sum === 4'hf) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        a = 4'h6; b = 4'h0; cin = 1'b0; #10;
        if ((sum === 4'h6) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        a = 4'h6; b = 4'h2; cin = 1'b1; #10;
        if ((sum === 4'h9) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        a = 4'h6; b = 4'h5; cin = 1'b0; #10;
        if ((sum === 4'hb) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        a = 4'h7; b = 4'h2; cin = 1'b1; #10;
        if ((sum === 4'ha) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        a = 4'h7; b = 4'h3; cin = 1'b1; #10;
        if ((sum === 4'hb) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        a = 4'h7; b = 4'h6; cin = 1'b1; #10;
        if ((sum === 4'he) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        a = 4'h8; b = 4'h6; cin = 1'b0; #10;
        if ((sum === 4'he) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        a = 4'h8; b = 4'h9; cin = 1'b1; #10;
        if ((sum === 4'h2) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        a = 4'h8; b = 4'hf; cin = 1'b1; #10;
        if ((sum === 4'h8) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        a = 4'h9; b = 4'h6; cin = 1'b1; #10;
        if ((sum === 4'h0) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        a = 4'ha; b = 4'ha; cin = 1'b1; #10;
        if ((sum === 4'h5) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        a = 4'hb; b = 4'h4; cin = 1'b1; #10;
        if ((sum === 4'h0) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        a = 4'hb; b = 4'h6; cin = 1'b1; #10;
        if ((sum === 4'h2) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        a = 4'hb; b = 4'h8; cin = 1'b0; #10;
        if ((sum === 4'h3) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        a = 4'hb; b = 4'ha; cin = 1'b1; #10;
        if ((sum === 4'h6) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        a = 4'hb; b = 4'he; cin = 1'b1; #10;
        if ((sum === 4'ha) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        a = 4'hc; b = 4'h2; cin = 1'b1; #10;
        if ((sum === 4'hf) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        a = 4'hc; b = 4'hb; cin = 1'b1; #10;
        if ((sum === 4'h8) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        a = 4'hd; b = 4'h1; cin = 1'b1; #10;
        if ((sum === 4'hf) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        a = 4'hd; b = 4'h2; cin = 1'b0; #10;
        if ((sum === 4'hf) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        a = 4'hd; b = 4'he; cin = 1'b1; #10;
        if ((sum === 4'hc) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        a = 4'he; b = 4'h0; cin = 1'b1; #10;
        if ((sum === 4'hf) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        a = 4'hf; b = 4'h0; cin = 1'b0; #10;
        if ((sum === 4'hf) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        a = 4'hf; b = 4'h9; cin = 1'b1; #10;
        if ((sum === 4'h9) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        a = 4'hf; b = 4'hc; cin = 1'b1; #10;
        if ((sum === 4'hc) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        a = 4'hf; b = 4'hf; cin = 1'b1; #10;
        if ((sum === 4'hf) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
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
