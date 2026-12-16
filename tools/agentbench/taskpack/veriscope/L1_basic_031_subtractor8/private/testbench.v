`timescale 1ns/1ps

module tb_subtractor8;
    reg [7:0] a;
    reg [7:0] b;
    wire [7:0] diff;

    // Instantiate the module under test
    subtractor8 uut (

        .a(a),
        .b(b),
        .diff(diff)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing subtractor8...");

        // Test 1
        a = 8'h0; b = 8'h0; #10;
        if ((diff === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        a = 8'h3; b = 8'h50; #10;
        if ((diff === 8'hb3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        a = 8'h11; b = 8'ha2; #10;
        if ((diff === 8'h6f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        a = 8'h17; b = 8'h39; #10;
        if ((diff === 8'hde)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        a = 8'h19; b = 8'h31; #10;
        if ((diff === 8'he8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        a = 8'h20; b = 8'h74; #10;
        if ((diff === 8'hac)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        a = 8'h21; b = 8'h78; #10;
        if ((diff === 8'ha9)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        a = 8'h28; b = 8'hf9; #10;
        if ((diff === 8'h2f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        a = 8'h34; b = 8'h99; #10;
        if ((diff === 8'h9b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        a = 8'h35; b = 8'hde; #10;
        if ((diff === 8'h57)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        a = 8'h3d; b = 8'haf; #10;
        if ((diff === 8'h8e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        a = 8'h3e; b = 8'ha; #10;
        if ((diff === 8'h34)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        a = 8'h3e; b = 8'h15; #10;
        if ((diff === 8'h29)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        a = 8'h40; b = 8'h3a; #10;
        if ((diff === 8'h6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        a = 8'h41; b = 8'h56; #10;
        if ((diff === 8'heb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        a = 8'h45; b = 8'h4e; #10;
        if ((diff === 8'hf7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        a = 8'h4b; b = 8'hcb; #10;
        if ((diff === 8'h80)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        a = 8'h51; b = 8'h3b; #10;
        if ((diff === 8'h16)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        a = 8'h55; b = 8'hea; #10;
        if ((diff === 8'h6b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        a = 8'h62; b = 8'h98; #10;
        if ((diff === 8'hca)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        a = 8'h65; b = 8'h4c; #10;
        if ((diff === 8'h19)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        a = 8'h6e; b = 8'h41; #10;
        if ((diff === 8'h2d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        a = 8'h73; b = 8'hc6; #10;
        if ((diff === 8'had)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        a = 8'h78; b = 8'h41; #10;
        if ((diff === 8'h37)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        a = 8'h81; b = 8'hbc; #10;
        if ((diff === 8'hc5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        a = 8'h8a; b = 8'h37; #10;
        if ((diff === 8'h53)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        a = 8'h8a; b = 8'h42; #10;
        if ((diff === 8'h48)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        a = 8'h90; b = 8'he1; #10;
        if ((diff === 8'haf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        a = 8'h91; b = 8'h7e; #10;
        if ((diff === 8'h13)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        a = 8'h95; b = 8'h84; #10;
        if ((diff === 8'h11)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        a = 8'h9a; b = 8'hb3; #10;
        if ((diff === 8'he7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        a = 8'ha1; b = 8'h91; #10;
        if ((diff === 8'h10)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        a = 8'ha2; b = 8'h91; #10;
        if ((diff === 8'h11)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        a = 8'ha3; b = 8'he2; #10;
        if ((diff === 8'hc1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        a = 8'hb3; b = 8'h49; #10;
        if ((diff === 8'h6a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        a = 8'hb8; b = 8'h46; #10;
        if ((diff === 8'h72)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        a = 8'hba; b = 8'hc; #10;
        if ((diff === 8'hae)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        a = 8'hc4; b = 8'h1; #10;
        if ((diff === 8'hc3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        a = 8'hc5; b = 8'h60; #10;
        if ((diff === 8'h65)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        a = 8'hc5; b = 8'h9a; #10;
        if ((diff === 8'h2b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        a = 8'hc5; b = 8'h9d; #10;
        if ((diff === 8'h28)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        a = 8'hc7; b = 8'hea; #10;
        if ((diff === 8'hdd)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        a = 8'hcb; b = 8'h96; #10;
        if ((diff === 8'h35)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        a = 8'hd2; b = 8'h54; #10;
        if ((diff === 8'h7e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        a = 8'hd3; b = 8'hf4; #10;
        if ((diff === 8'hdf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        a = 8'hd4; b = 8'h28; #10;
        if ((diff === 8'hac)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        a = 8'hd4; b = 8'h40; #10;
        if ((diff === 8'h94)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        a = 8'hd6; b = 8'hec; #10;
        if ((diff === 8'hea)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        a = 8'hf3; b = 8'h87; #10;
        if ((diff === 8'h6c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        a = 8'hf7; b = 8'hd6; #10;
        if ((diff === 8'h21)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        a = 8'hf9; b = 8'h6b; #10;
        if ((diff === 8'h8e)) begin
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
