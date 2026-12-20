`timescale 1ns/1ps

module tb_mux4to1_8bit;
    reg [7:0] a;
    reg [7:0] b;
    reg [7:0] c;
    reg [7:0] d;
    reg [1:0] sel;
    wire [7:0] y;

    // Instantiate the module under test
    mux4to1_8bit uut (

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
        $display("Testing mux4to1_8bit...");

        // Test 1
        a = 8'h0; b = 8'h0; c = 8'h0; d = 8'h0; sel = 2'h0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        a = 8'h5; b = 8'hb3; c = 8'h78; d = 8'h5; sel = 2'h3; #10;
        if ((y === 8'h5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        a = 8'h12; b = 8'he4; c = 8'h91; d = 8'h74; sel = 2'h2; #10;
        if ((y === 8'h91)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        a = 8'h1d; b = 8'h47; c = 8'hdc; d = 8'hf1; sel = 2'h1; #10;
        if ((y === 8'h47)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        a = 8'h1d; b = 8'h98; c = 8'hd2; d = 8'h48; sel = 2'h1; #10;
        if ((y === 8'h98)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        a = 8'h23; b = 8'h83; c = 8'h4c; d = 8'hce; sel = 2'h2; #10;
        if ((y === 8'h4c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        a = 8'h24; b = 8'hc3; c = 8'hfd; d = 8'h85; sel = 2'h3; #10;
        if ((y === 8'h85)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        a = 8'h26; b = 8'hd6; c = 8'h9f; d = 8'he; sel = 2'h3; #10;
        if ((y === 8'he)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        a = 8'h28; b = 8'ha1; c = 8'h78; d = 8'ha7; sel = 2'h1; #10;
        if ((y === 8'ha1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        a = 8'h29; b = 8'he2; c = 8'hcc; d = 8'ha7; sel = 2'h1; #10;
        if ((y === 8'he2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        a = 8'h2d; b = 8'h5a; c = 8'h90; d = 8'h2b; sel = 2'h2; #10;
        if ((y === 8'h90)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        a = 8'h37; b = 8'h90; c = 8'h93; d = 8'h7d; sel = 2'h3; #10;
        if ((y === 8'h7d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        a = 8'h39; b = 8'h2d; c = 8'h4c; d = 8'h10; sel = 2'h3; #10;
        if ((y === 8'h10)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        a = 8'h3d; b = 8'hb; c = 8'h65; d = 8'hcf; sel = 2'h1; #10;
        if ((y === 8'hb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        a = 8'h42; b = 8'hee; c = 8'h9f; d = 8'h61; sel = 2'h2; #10;
        if ((y === 8'h9f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        a = 8'h45; b = 8'h7b; c = 8'hcd; d = 8'h7e; sel = 2'h3; #10;
        if ((y === 8'h7e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        a = 8'h48; b = 8'h8f; c = 8'h1b; d = 8'h9c; sel = 2'h0; #10;
        if ((y === 8'h48)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        a = 8'h52; b = 8'h69; c = 8'h68; d = 8'h71; sel = 2'h1; #10;
        if ((y === 8'h69)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        a = 8'h53; b = 8'h5f; c = 8'h3b; d = 8'h0; sel = 2'h3; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        a = 8'h56; b = 8'hae; c = 8'he8; d = 8'hb2; sel = 2'h0; #10;
        if ((y === 8'h56)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        a = 8'h59; b = 8'h1f; c = 8'h50; d = 8'h93; sel = 2'h1; #10;
        if ((y === 8'h1f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        a = 8'h5f; b = 8'h7a; c = 8'hf2; d = 8'had; sel = 2'h0; #10;
        if ((y === 8'h5f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        a = 8'h6a; b = 8'hcb; c = 8'he8; d = 8'ha1; sel = 2'h3; #10;
        if ((y === 8'ha1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        a = 8'h6c; b = 8'h17; c = 8'h3c; d = 8'he7; sel = 2'h1; #10;
        if ((y === 8'h17)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        a = 8'h77; b = 8'h4c; c = 8'h96; d = 8'h55; sel = 2'h1; #10;
        if ((y === 8'h4c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        a = 8'h7b; b = 8'h33; c = 8'h61; d = 8'h13; sel = 2'h0; #10;
        if ((y === 8'h7b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        a = 8'h7f; b = 8'ha7; c = 8'hbe; d = 8'hd2; sel = 2'h1; #10;
        if ((y === 8'ha7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        a = 8'h80; b = 8'he; c = 8'h16; d = 8'hf6; sel = 2'h2; #10;
        if ((y === 8'h16)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        a = 8'h82; b = 8'h12; c = 8'hba; d = 8'h15; sel = 2'h3; #10;
        if ((y === 8'h15)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        a = 8'h89; b = 8'hbc; c = 8'hc6; d = 8'hf8; sel = 2'h3; #10;
        if ((y === 8'hf8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        a = 8'h8b; b = 8'h2b; c = 8'hd0; d = 8'h35; sel = 2'h2; #10;
        if ((y === 8'hd0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        a = 8'h8b; b = 8'h6c; c = 8'h8d; d = 8'hcc; sel = 2'h3; #10;
        if ((y === 8'hcc)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        a = 8'h9a; b = 8'hce; c = 8'had; d = 8'h4c; sel = 2'h2; #10;
        if ((y === 8'had)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        a = 8'h9c; b = 8'hd3; c = 8'hc; d = 8'h93; sel = 2'h0; #10;
        if ((y === 8'h9c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        a = 8'ha4; b = 8'hda; c = 8'hb8; d = 8'h3e; sel = 2'h0; #10;
        if ((y === 8'ha4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        a = 8'had; b = 8'h47; c = 8'hcb; d = 8'hea; sel = 2'h2; #10;
        if ((y === 8'hcb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        a = 8'had; b = 8'he1; c = 8'h99; d = 8'h86; sel = 2'h1; #10;
        if ((y === 8'he1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        a = 8'hae; b = 8'h5c; c = 8'h1d; d = 8'h9b; sel = 2'h0; #10;
        if ((y === 8'hae)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        a = 8'hb2; b = 8'h9a; c = 8'h41; d = 8'hfa; sel = 2'h3; #10;
        if ((y === 8'hfa)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        a = 8'hb8; b = 8'hbd; c = 8'h54; d = 8'hf4; sel = 2'h2; #10;
        if ((y === 8'h54)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        a = 8'hbb; b = 8'h46; c = 8'hdb; d = 8'h18; sel = 2'h1; #10;
        if ((y === 8'h46)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        a = 8'hbd; b = 8'hb2; c = 8'h83; d = 8'h59; sel = 2'h2; #10;
        if ((y === 8'h83)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        a = 8'hc3; b = 8'h36; c = 8'h94; d = 8'h3a; sel = 2'h2; #10;
        if ((y === 8'h94)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        a = 8'hd3; b = 8'h32; c = 8'h3d; d = 8'h40; sel = 2'h1; #10;
        if ((y === 8'h32)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        a = 8'hdc; b = 8'h56; c = 8'h5d; d = 8'hb6; sel = 2'h1; #10;
        if ((y === 8'h56)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        a = 8'hdd; b = 8'h92; c = 8'hce; d = 8'h5c; sel = 2'h3; #10;
        if ((y === 8'h5c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        a = 8'hec; b = 8'hd3; c = 8'h83; d = 8'h4e; sel = 2'h3; #10;
        if ((y === 8'h4e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        a = 8'hf3; b = 8'h1c; c = 8'hdc; d = 8'h74; sel = 2'h0; #10;
        if ((y === 8'hf3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        a = 8'hf4; b = 8'h82; c = 8'h4c; d = 8'h99; sel = 2'h2; #10;
        if ((y === 8'h4c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        a = 8'hf7; b = 8'h41; c = 8'h9f; d = 8'h4e; sel = 2'h3; #10;
        if ((y === 8'h4e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        a = 8'hf9; b = 8'hc5; c = 8'h8d; d = 8'h2a; sel = 2'h0; #10;
        if ((y === 8'hf9)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        a = 8'hff; b = 8'hff; c = 8'hff; d = 8'hff; sel = 2'h3; #10;
        if ((y === 8'hff)) begin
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
