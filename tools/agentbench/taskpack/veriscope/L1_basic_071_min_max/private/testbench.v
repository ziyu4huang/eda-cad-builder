`timescale 1ns/1ps

module tb_min_max;
    reg [7:0] a;
    reg [7:0] b;
    wire [7:0] min;
    wire [7:0] max;

    // Instantiate the module under test
    min_max uut (

        .a(a),
        .b(b),
        .min(min),
        .max(max)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing min_max...");

        // Test 1
        a = 8'h0; b = 8'h0; #10;
        if ((min === 8'h0) && (max === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        a = 8'hc; b = 8'hee; #10;
        if ((min === 8'hc) && (max === 8'hee)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        a = 8'h12; b = 8'h76; #10;
        if ((min === 8'h12) && (max === 8'h76)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        a = 8'h13; b = 8'hce; #10;
        if ((min === 8'h13) && (max === 8'hce)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        a = 8'h1a; b = 8'hae; #10;
        if ((min === 8'h1a) && (max === 8'hae)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        a = 8'h1b; b = 8'h39; #10;
        if ((min === 8'h1b) && (max === 8'h39)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        a = 8'h1f; b = 8'h52; #10;
        if ((min === 8'h1f) && (max === 8'h52)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        a = 8'h20; b = 8'hb; #10;
        if ((min === 8'hb) && (max === 8'h20)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        a = 8'h21; b = 8'hb; #10;
        if ((min === 8'hb) && (max === 8'h21)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        a = 8'h2c; b = 8'h16; #10;
        if ((min === 8'h16) && (max === 8'h2c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        a = 8'h36; b = 8'h5f; #10;
        if ((min === 8'h36) && (max === 8'h5f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        a = 8'h38; b = 8'h7; #10;
        if ((min === 8'h7) && (max === 8'h38)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        a = 8'h40; b = 8'h2d; #10;
        if ((min === 8'h2d) && (max === 8'h40)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        a = 8'h48; b = 8'hfb; #10;
        if ((min === 8'h48) && (max === 8'hfb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        a = 8'h56; b = 8'h36; #10;
        if ((min === 8'h36) && (max === 8'h56)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        a = 8'h5a; b = 8'hab; #10;
        if ((min === 8'h5a) && (max === 8'hab)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        a = 8'h5c; b = 8'h35; #10;
        if ((min === 8'h35) && (max === 8'h5c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        a = 8'h63; b = 8'h3; #10;
        if ((min === 8'h3) && (max === 8'h63)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        a = 8'h67; b = 8'h29; #10;
        if ((min === 8'h29) && (max === 8'h67)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        a = 8'h67; b = 8'h79; #10;
        if ((min === 8'h67) && (max === 8'h79)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        a = 8'h76; b = 8'h97; #10;
        if ((min === 8'h76) && (max === 8'h97)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        a = 8'h7c; b = 8'hc5; #10;
        if ((min === 8'h7c) && (max === 8'hc5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        a = 8'h7e; b = 8'hfa; #10;
        if ((min === 8'h7e) && (max === 8'hfa)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        a = 8'h81; b = 8'hf1; #10;
        if ((min === 8'h81) && (max === 8'hf1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        a = 8'h87; b = 8'hae; #10;
        if ((min === 8'h87) && (max === 8'hae)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        a = 8'h89; b = 8'hcf; #10;
        if ((min === 8'h89) && (max === 8'hcf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        a = 8'h8c; b = 8'hfa; #10;
        if ((min === 8'h8c) && (max === 8'hfa)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        a = 8'h8e; b = 8'h1f; #10;
        if ((min === 8'h1f) && (max === 8'h8e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        a = 8'h9b; b = 8'h2f; #10;
        if ((min === 8'h2f) && (max === 8'h9b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        a = 8'hb0; b = 8'h12; #10;
        if ((min === 8'h12) && (max === 8'hb0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        a = 8'hb0; b = 8'h43; #10;
        if ((min === 8'h43) && (max === 8'hb0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        a = 8'hb5; b = 8'haf; #10;
        if ((min === 8'haf) && (max === 8'hb5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        a = 8'hb8; b = 8'hbd; #10;
        if ((min === 8'hb8) && (max === 8'hbd)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        a = 8'hc0; b = 8'h6b; #10;
        if ((min === 8'h6b) && (max === 8'hc0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        a = 8'hc2; b = 8'haa; #10;
        if ((min === 8'haa) && (max === 8'hc2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        a = 8'hc5; b = 8'h6e; #10;
        if ((min === 8'h6e) && (max === 8'hc5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        a = 8'hd2; b = 8'hc7; #10;
        if ((min === 8'hc7) && (max === 8'hd2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        a = 8'hd3; b = 8'h40; #10;
        if ((min === 8'h40) && (max === 8'hd3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        a = 8'hd4; b = 8'h68; #10;
        if ((min === 8'h68) && (max === 8'hd4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        a = 8'hde; b = 8'h66; #10;
        if ((min === 8'h66) && (max === 8'hde)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        a = 8'hde; b = 8'hb0; #10;
        if ((min === 8'hb0) && (max === 8'hde)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        a = 8'hdf; b = 8'h4f; #10;
        if ((min === 8'h4f) && (max === 8'hdf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        a = 8'he5; b = 8'h96; #10;
        if ((min === 8'h96) && (max === 8'he5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        a = 8'he7; b = 8'hee; #10;
        if ((min === 8'he7) && (max === 8'hee)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        a = 8'hea; b = 8'h4c; #10;
        if ((min === 8'h4c) && (max === 8'hea)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        a = 8'heb; b = 8'h6d; #10;
        if ((min === 8'h6d) && (max === 8'heb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        a = 8'heb; b = 8'hea; #10;
        if ((min === 8'hea) && (max === 8'heb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        a = 8'hf2; b = 8'h73; #10;
        if ((min === 8'h73) && (max === 8'hf2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        a = 8'hf4; b = 8'he0; #10;
        if ((min === 8'he0) && (max === 8'hf4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        a = 8'hf6; b = 8'h85; #10;
        if ((min === 8'h85) && (max === 8'hf6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        a = 8'hfb; b = 8'hfd; #10;
        if ((min === 8'hfb) && (max === 8'hfd)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        a = 8'hff; b = 8'hff; #10;
        if ((min === 8'hff) && (max === 8'hff)) begin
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
