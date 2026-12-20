`timescale 1ns/1ps

module tb_abs_diff;
    reg [7:0] a;
    reg [7:0] b;
    wire [7:0] diff;

    // Instantiate the module under test
    abs_diff uut (

        .a(a),
        .b(b),
        .diff(diff)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing abs_diff...");

        // Test 1
        a = 8'h0; b = 8'h0; #10;
        if ((diff === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        a = 8'h6; b = 8'h78; #10;
        if ((diff === 8'h72)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        a = 8'h11; b = 8'ha8; #10;
        if ((diff === 8'h97)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        a = 8'h12; b = 8'h1; #10;
        if ((diff === 8'h11)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        a = 8'h14; b = 8'h2a; #10;
        if ((diff === 8'h16)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        a = 8'h15; b = 8'h3d; #10;
        if ((diff === 8'h28)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        a = 8'h1b; b = 8'h5; #10;
        if ((diff === 8'h16)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        a = 8'h20; b = 8'h6d; #10;
        if ((diff === 8'h4d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        a = 8'h23; b = 8'hfc; #10;
        if ((diff === 8'hd9)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        a = 8'h3c; b = 8'h6b; #10;
        if ((diff === 8'h2f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        a = 8'h40; b = 8'h59; #10;
        if ((diff === 8'h19)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        a = 8'h45; b = 8'h86; #10;
        if ((diff === 8'h41)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        a = 8'h56; b = 8'h88; #10;
        if ((diff === 8'h32)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        a = 8'h56; b = 8'hec; #10;
        if ((diff === 8'h96)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        a = 8'h58; b = 8'hf4; #10;
        if ((diff === 8'h9c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        a = 8'h59; b = 8'h10; #10;
        if ((diff === 8'h49)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        a = 8'h65; b = 8'h16; #10;
        if ((diff === 8'h4f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        a = 8'h69; b = 8'he1; #10;
        if ((diff === 8'h78)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        a = 8'h6c; b = 8'h1d; #10;
        if ((diff === 8'h4f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        a = 8'h6d; b = 8'h33; #10;
        if ((diff === 8'h3a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        a = 8'h6d; b = 8'h59; #10;
        if ((diff === 8'h14)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        a = 8'h72; b = 8'h4; #10;
        if ((diff === 8'h6e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        a = 8'h74; b = 8'h5c; #10;
        if ((diff === 8'h18)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        a = 8'h7a; b = 8'h32; #10;
        if ((diff === 8'h48)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        a = 8'h7a; b = 8'h38; #10;
        if ((diff === 8'h42)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        a = 8'h7f; b = 8'h7a; #10;
        if ((diff === 8'h5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        a = 8'h86; b = 8'hf1; #10;
        if ((diff === 8'h6b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        a = 8'h8c; b = 8'h36; #10;
        if ((diff === 8'h56)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        a = 8'h8e; b = 8'h12; #10;
        if ((diff === 8'h7c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        a = 8'h90; b = 8'h8e; #10;
        if ((diff === 8'h2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        a = 8'h91; b = 8'h99; #10;
        if ((diff === 8'h8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        a = 8'h98; b = 8'hb3; #10;
        if ((diff === 8'h1b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        a = 8'h9b; b = 8'h82; #10;
        if ((diff === 8'h19)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        a = 8'h9b; b = 8'h97; #10;
        if ((diff === 8'h4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        a = 8'h9d; b = 8'h8; #10;
        if ((diff === 8'h95)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        a = 8'h9d; b = 8'h93; #10;
        if ((diff === 8'ha)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        a = 8'ha4; b = 8'h7d; #10;
        if ((diff === 8'h27)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        a = 8'hb1; b = 8'h85; #10;
        if ((diff === 8'h2c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        a = 8'hb8; b = 8'h72; #10;
        if ((diff === 8'h46)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        a = 8'hb9; b = 8'h79; #10;
        if ((diff === 8'h40)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        a = 8'hbc; b = 8'h1f; #10;
        if ((diff === 8'h9d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        a = 8'hc5; b = 8'h33; #10;
        if ((diff === 8'h92)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        a = 8'hcc; b = 8'hc4; #10;
        if ((diff === 8'h8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        a = 8'hd6; b = 8'hc8; #10;
        if ((diff === 8'he)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        a = 8'hda; b = 8'hb2; #10;
        if ((diff === 8'h28)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        a = 8'he1; b = 8'h11; #10;
        if ((diff === 8'hd0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        a = 8'he1; b = 8'h70; #10;
        if ((diff === 8'h71)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        a = 8'he8; b = 8'h5d; #10;
        if ((diff === 8'h8b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        a = 8'hed; b = 8'h0; #10;
        if ((diff === 8'hed)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        a = 8'hf2; b = 8'hc8; #10;
        if ((diff === 8'h2a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        a = 8'hf3; b = 8'h6f; #10;
        if ((diff === 8'h84)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        a = 8'hff; b = 8'hff; #10;
        if ((diff === 8'h0)) begin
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
