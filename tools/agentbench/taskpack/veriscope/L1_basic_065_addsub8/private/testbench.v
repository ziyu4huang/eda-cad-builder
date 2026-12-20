`timescale 1ns/1ps

module tb_addsub8;
    reg [7:0] a;
    reg [7:0] b;
    reg sub;
    wire [7:0] result;

    // Instantiate the module under test
    addsub8 uut (

        .a(a),
        .b(b),
        .sub(sub),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing addsub8...");

        // Test 1
        a = 8'h0; b = 8'h0; sub = 1'b0; #10;
        if ((result === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        a = 8'h3; b = 8'h93; sub = 1'b1; #10;
        if ((result === 8'h70)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        a = 8'h6; b = 8'hbf; sub = 1'b0; #10;
        if ((result === 8'hc5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        a = 8'hb; b = 8'had; sub = 1'b0; #10;
        if ((result === 8'hb8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        a = 8'h11; b = 8'h84; sub = 1'b1; #10;
        if ((result === 8'h8d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        a = 8'h13; b = 8'h5e; sub = 1'b0; #10;
        if ((result === 8'h71)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        a = 8'h1b; b = 8'h89; sub = 1'b0; #10;
        if ((result === 8'ha4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        a = 8'h25; b = 8'hbc; sub = 1'b1; #10;
        if ((result === 8'h69)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        a = 8'h26; b = 8'hab; sub = 1'b1; #10;
        if ((result === 8'h7b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        a = 8'h28; b = 8'hb4; sub = 1'b0; #10;
        if ((result === 8'hdc)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        a = 8'h31; b = 8'h37; sub = 1'b1; #10;
        if ((result === 8'hfa)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        a = 8'h35; b = 8'h34; sub = 1'b1; #10;
        if ((result === 8'h1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        a = 8'h38; b = 8'hb5; sub = 1'b0; #10;
        if ((result === 8'hed)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        a = 8'h41; b = 8'hb2; sub = 1'b0; #10;
        if ((result === 8'hf3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        a = 8'h44; b = 8'h48; sub = 1'b1; #10;
        if ((result === 8'hfc)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        a = 8'h48; b = 8'h62; sub = 1'b1; #10;
        if ((result === 8'he6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        a = 8'h55; b = 8'h28; sub = 1'b0; #10;
        if ((result === 8'h7d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        a = 8'h61; b = 8'ha8; sub = 1'b1; #10;
        if ((result === 8'hb9)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        a = 8'h6d; b = 8'hc6; sub = 1'b1; #10;
        if ((result === 8'ha7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        a = 8'h70; b = 8'hfa; sub = 1'b1; #10;
        if ((result === 8'h76)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        a = 8'h71; b = 8'h8; sub = 1'b0; #10;
        if ((result === 8'h79)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        a = 8'h71; b = 8'hbe; sub = 1'b1; #10;
        if ((result === 8'hb3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        a = 8'h79; b = 8'h7f; sub = 1'b1; #10;
        if ((result === 8'hfa)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        a = 8'h7a; b = 8'h4a; sub = 1'b0; #10;
        if ((result === 8'hc4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        a = 8'h80; b = 8'h70; sub = 1'b0; #10;
        if ((result === 8'hf0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        a = 8'h8a; b = 8'h84; sub = 1'b0; #10;
        if ((result === 8'he)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        a = 8'h8a; b = 8'h98; sub = 1'b0; #10;
        if ((result === 8'h22)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        a = 8'h8f; b = 8'h4f; sub = 1'b1; #10;
        if ((result === 8'h40)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        a = 8'h8f; b = 8'ha9; sub = 1'b1; #10;
        if ((result === 8'he6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        a = 8'h90; b = 8'h72; sub = 1'b1; #10;
        if ((result === 8'h1e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        a = 8'h94; b = 8'hb; sub = 1'b0; #10;
        if ((result === 8'h9f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        a = 8'h97; b = 8'h98; sub = 1'b0; #10;
        if ((result === 8'h2f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        a = 8'ha0; b = 8'h2e; sub = 1'b1; #10;
        if ((result === 8'h72)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        a = 8'ha4; b = 8'h2c; sub = 1'b1; #10;
        if ((result === 8'h78)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        a = 8'ha9; b = 8'h51; sub = 1'b1; #10;
        if ((result === 8'h58)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        a = 8'hab; b = 8'h2f; sub = 1'b1; #10;
        if ((result === 8'h7c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        a = 8'hb0; b = 8'h76; sub = 1'b1; #10;
        if ((result === 8'h3a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        a = 8'hb5; b = 8'hbe; sub = 1'b0; #10;
        if ((result === 8'h73)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        a = 8'hb7; b = 8'h8e; sub = 1'b0; #10;
        if ((result === 8'h45)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        a = 8'hc5; b = 8'h5e; sub = 1'b0; #10;
        if ((result === 8'h23)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        a = 8'hca; b = 8'he2; sub = 1'b1; #10;
        if ((result === 8'he8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        a = 8'hcb; b = 8'hcb; sub = 1'b1; #10;
        if ((result === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        a = 8'hcd; b = 8'hc8; sub = 1'b0; #10;
        if ((result === 8'h95)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        a = 8'hd2; b = 8'h4e; sub = 1'b1; #10;
        if ((result === 8'h84)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        a = 8'hd9; b = 8'h12; sub = 1'b1; #10;
        if ((result === 8'hc7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        a = 8'he5; b = 8'he3; sub = 1'b1; #10;
        if ((result === 8'h2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        a = 8'hf3; b = 8'he8; sub = 1'b0; #10;
        if ((result === 8'hdb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        a = 8'hf4; b = 8'ha; sub = 1'b1; #10;
        if ((result === 8'hea)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        a = 8'hf5; b = 8'h58; sub = 1'b0; #10;
        if ((result === 8'h4d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        a = 8'hfc; b = 8'h2e; sub = 1'b0; #10;
        if ((result === 8'h2a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        a = 8'hfd; b = 8'h34; sub = 1'b1; #10;
        if ((result === 8'hc9)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        a = 8'hff; b = 8'hff; sub = 1'b1; #10;
        if ((result === 8'h0)) begin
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
