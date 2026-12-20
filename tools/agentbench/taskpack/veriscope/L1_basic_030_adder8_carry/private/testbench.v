`timescale 1ns/1ps

module tb_adder8_carry;
    reg [7:0] a;
    reg [7:0] b;
    wire [7:0] sum;
    wire cout;

    // Instantiate the module under test
    adder8_carry uut (

        .a(a),
        .b(b),
        .sum(sum),
        .cout(cout)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing adder8_carry...");

        // Test 1
        a = 8'h0; b = 8'h0; #10;
        if ((sum === 8'h0) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        a = 8'ha; b = 8'h95; #10;
        if ((sum === 8'h9f) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        a = 8'h10; b = 8'hbf; #10;
        if ((sum === 8'hcf) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        a = 8'h12; b = 8'h38; #10;
        if ((sum === 8'h4a) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        a = 8'h13; b = 8'hae; #10;
        if ((sum === 8'hc1) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        a = 8'h14; b = 8'hf8; #10;
        if ((sum === 8'hc) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        a = 8'h23; b = 8'h9b; #10;
        if ((sum === 8'hbe) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        a = 8'h24; b = 8'h2e; #10;
        if ((sum === 8'h52) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        a = 8'h34; b = 8'h7a; #10;
        if ((sum === 8'hae) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        a = 8'h35; b = 8'ha; #10;
        if ((sum === 8'h3f) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        a = 8'h3d; b = 8'h5c; #10;
        if ((sum === 8'h99) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        a = 8'h46; b = 8'h1b; #10;
        if ((sum === 8'h61) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        a = 8'h48; b = 8'h5a; #10;
        if ((sum === 8'ha2) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        a = 8'h4a; b = 8'h6d; #10;
        if ((sum === 8'hb7) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        a = 8'h51; b = 8'hc8; #10;
        if ((sum === 8'h19) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        a = 8'h53; b = 8'h3a; #10;
        if ((sum === 8'h8d) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        a = 8'h56; b = 8'h39; #10;
        if ((sum === 8'h8f) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        a = 8'h58; b = 8'h24; #10;
        if ((sum === 8'h7c) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        a = 8'h63; b = 8'hf3; #10;
        if ((sum === 8'h56) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        a = 8'h66; b = 8'h4b; #10;
        if ((sum === 8'hb1) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        a = 8'h6d; b = 8'h26; #10;
        if ((sum === 8'h93) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        a = 8'h74; b = 8'ha6; #10;
        if ((sum === 8'h1a) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        a = 8'h7f; b = 8'h88; #10;
        if ((sum === 8'h7) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        a = 8'h88; b = 8'hf5; #10;
        if ((sum === 8'h7d) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        a = 8'h8a; b = 8'h57; #10;
        if ((sum === 8'he1) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        a = 8'h8f; b = 8'h9c; #10;
        if ((sum === 8'h2b) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        a = 8'h93; b = 8'hdf; #10;
        if ((sum === 8'h72) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        a = 8'h9a; b = 8'hce; #10;
        if ((sum === 8'h68) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        a = 8'h9b; b = 8'h3d; #10;
        if ((sum === 8'hd8) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        a = 8'h9d; b = 8'h9; #10;
        if ((sum === 8'ha6) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        a = 8'h9d; b = 8'hf5; #10;
        if ((sum === 8'h92) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        a = 8'h9f; b = 8'hd4; #10;
        if ((sum === 8'h73) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        a = 8'ha0; b = 8'h2a; #10;
        if ((sum === 8'hca) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        a = 8'ha6; b = 8'h8f; #10;
        if ((sum === 8'h35) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        a = 8'ha8; b = 8'h48; #10;
        if ((sum === 8'hf0) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        a = 8'hac; b = 8'h90; #10;
        if ((sum === 8'h3c) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        a = 8'hbd; b = 8'hc1; #10;
        if ((sum === 8'h7e) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        a = 8'hbf; b = 8'h4; #10;
        if ((sum === 8'hc3) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        a = 8'hc3; b = 8'hab; #10;
        if ((sum === 8'h6e) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        a = 8'hcc; b = 8'h1d; #10;
        if ((sum === 8'he9) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        a = 8'hce; b = 8'h7f; #10;
        if ((sum === 8'h4d) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        a = 8'hcf; b = 8'h14; #10;
        if ((sum === 8'he3) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        a = 8'hd8; b = 8'h2c; #10;
        if ((sum === 8'h4) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        a = 8'hde; b = 8'h50; #10;
        if ((sum === 8'h2e) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        a = 8'he2; b = 8'h4d; #10;
        if ((sum === 8'h2f) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        a = 8'heb; b = 8'h8; #10;
        if ((sum === 8'hf3) && (cout === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        a = 8'hef; b = 8'hd2; #10;
        if ((sum === 8'hc1) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        a = 8'hf9; b = 8'hed; #10;
        if ((sum === 8'he6) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        a = 8'hfa; b = 8'h28; #10;
        if ((sum === 8'h22) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        a = 8'hfe; b = 8'h5; #10;
        if ((sum === 8'h3) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        a = 8'hff; b = 8'hb; #10;
        if ((sum === 8'ha) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        a = 8'hff; b = 8'hff; #10;
        if ((sum === 8'hfe) && (cout === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 52");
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
