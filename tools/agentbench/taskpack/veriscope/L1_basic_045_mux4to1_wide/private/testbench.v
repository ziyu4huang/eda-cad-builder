`timescale 1ns/1ps

module tb_mux4to1_wide;
    reg [15:0] a;
    reg [15:0] b;
    reg [15:0] c;
    reg [15:0] d;
    reg [1:0] sel;
    wire [15:0] y;

    // Instantiate the module under test
    mux4to1_wide uut (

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
        $display("Testing mux4to1_wide...");

        // Test 1
        a = 16'h0; b = 16'h0; c = 16'h0; d = 16'h0; sel = 2'h0; #10;
        if ((y === 16'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        a = 16'h79b; b = 16'he64c; c = 16'h5f18; d = 16'he4bf; sel = 2'h2; #10;
        if ((y === 16'h5f18)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        a = 16'h8f8; b = 16'hf0e6; c = 16'h4009; d = 16'h17af; sel = 2'h3; #10;
        if ((y === 16'h17af)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        a = 16'h10ef; b = 16'h8084; c = 16'h5f8f; d = 16'he7a1; sel = 2'h0; #10;
        if ((y === 16'h10ef)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        a = 16'h3692; b = 16'h1081; c = 16'h1af4; d = 16'h9f2c; sel = 2'h3; #10;
        if ((y === 16'h9f2c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        a = 16'h37d4; b = 16'hc295; c = 16'hbc85; d = 16'hf06f; sel = 2'h0; #10;
        if ((y === 16'h37d4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        a = 16'h3d7f; b = 16'h58ff; c = 16'hb09; d = 16'hdde0; sel = 2'h0; #10;
        if ((y === 16'h3d7f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        a = 16'h41d0; b = 16'h672e; c = 16'hb752; d = 16'h6e8d; sel = 2'h3; #10;
        if ((y === 16'h6e8d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        a = 16'h4845; b = 16'hdadf; c = 16'hf37b; d = 16'h8618; sel = 2'h3; #10;
        if ((y === 16'h8618)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        a = 16'h4892; b = 16'h7ee8; c = 16'ha37e; d = 16'h2c7f; sel = 2'h1; #10;
        if ((y === 16'h7ee8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        a = 16'h48eb; b = 16'h9312; c = 16'ha45f; d = 16'h83fe; sel = 2'h2; #10;
        if ((y === 16'ha45f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        a = 16'h51bc; b = 16'he6ab; c = 16'h6c03; d = 16'hd7e3; sel = 2'h2; #10;
        if ((y === 16'h6c03)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        a = 16'h5411; b = 16'h6a5d; c = 16'hd37e; d = 16'hb9ed; sel = 2'h3; #10;
        if ((y === 16'hb9ed)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        a = 16'h5800; b = 16'he933; c = 16'h4ef3; d = 16'he056; sel = 2'h2; #10;
        if ((y === 16'h4ef3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        a = 16'h58d8; b = 16'h9eb5; c = 16'hca14; d = 16'hfb1d; sel = 2'h3; #10;
        if ((y === 16'hfb1d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        a = 16'h648b; b = 16'h66be; c = 16'h4b9e; d = 16'h69b7; sel = 2'h3; #10;
        if ((y === 16'h69b7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        a = 16'h64ba; b = 16'h9e5d; c = 16'h7ba1; d = 16'he2bb; sel = 2'h0; #10;
        if ((y === 16'h64ba)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        a = 16'h65c3; b = 16'hec96; c = 16'hcfa0; d = 16'ha764; sel = 2'h0; #10;
        if ((y === 16'h65c3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        a = 16'h6828; b = 16'h2bba; c = 16'h371a; d = 16'h7c24; sel = 2'h0; #10;
        if ((y === 16'h6828)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        a = 16'h6837; b = 16'hd1d3; c = 16'hf50c; d = 16'hac1d; sel = 2'h1; #10;
        if ((y === 16'hd1d3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        a = 16'h7443; b = 16'h4b3d; c = 16'he349; d = 16'h78d8; sel = 2'h1; #10;
        if ((y === 16'h4b3d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        a = 16'h7ee7; b = 16'h4a68; c = 16'he02; d = 16'heb16; sel = 2'h1; #10;
        if ((y === 16'h4a68)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        a = 16'h8231; b = 16'he282; c = 16'h9dca; d = 16'hba8d; sel = 2'h2; #10;
        if ((y === 16'h9dca)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        a = 16'h8375; b = 16'h31d5; c = 16'h71a0; d = 16'hc0bb; sel = 2'h2; #10;
        if ((y === 16'h71a0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        a = 16'h8bbb; b = 16'h3e25; c = 16'hd095; d = 16'h120d; sel = 2'h2; #10;
        if ((y === 16'hd095)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        a = 16'h8c93; b = 16'hf0b1; c = 16'ha9e9; d = 16'h33d5; sel = 2'h2; #10;
        if ((y === 16'ha9e9)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        a = 16'h8fbf; b = 16'he717; c = 16'h74c0; d = 16'h5003; sel = 2'h0; #10;
        if ((y === 16'h8fbf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        a = 16'h909b; b = 16'h2a6d; c = 16'hf7a2; d = 16'hcd59; sel = 2'h2; #10;
        if ((y === 16'hf7a2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        a = 16'h95dd; b = 16'h28a7; c = 16'hd711; d = 16'h7523; sel = 2'h3; #10;
        if ((y === 16'h7523)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        a = 16'h9c80; b = 16'h58e5; c = 16'h7f1e; d = 16'hb98f; sel = 2'h2; #10;
        if ((y === 16'h7f1e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        a = 16'ha48e; b = 16'hb655; c = 16'hbb59; d = 16'hd5bf; sel = 2'h3; #10;
        if ((y === 16'hd5bf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        a = 16'hb6bf; b = 16'h29bf; c = 16'hd63c; d = 16'h614b; sel = 2'h1; #10;
        if ((y === 16'h29bf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        a = 16'hb89d; b = 16'h4f03; c = 16'h7577; d = 16'h6649; sel = 2'h2; #10;
        if ((y === 16'h7577)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        a = 16'hbc18; b = 16'h38c4; c = 16'h5de3; d = 16'h6cc4; sel = 2'h2; #10;
        if ((y === 16'h5de3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        a = 16'hc260; b = 16'heb56; c = 16'h29ca; d = 16'h7513; sel = 2'h3; #10;
        if ((y === 16'h7513)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        a = 16'hc27d; b = 16'h1d42; c = 16'h7cae; d = 16'h4834; sel = 2'h2; #10;
        if ((y === 16'h7cae)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        a = 16'hc3b8; b = 16'h2a59; c = 16'ha323; d = 16'h9de3; sel = 2'h2; #10;
        if ((y === 16'ha323)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        a = 16'hc79b; b = 16'h9613; c = 16'hcee5; d = 16'h766d; sel = 2'h1; #10;
        if ((y === 16'h9613)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        a = 16'hc824; b = 16'h5ece; c = 16'h37fa; d = 16'hfbd; sel = 2'h0; #10;
        if ((y === 16'hc824)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        a = 16'hca67; b = 16'h10ce; c = 16'hd003; d = 16'h6901; sel = 2'h1; #10;
        if ((y === 16'h10ce)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        a = 16'hcdb7; b = 16'hd75e; c = 16'h9a6f; d = 16'h3c58; sel = 2'h2; #10;
        if ((y === 16'h9a6f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        a = 16'hcfb7; b = 16'h8451; c = 16'h6c60; d = 16'hff85; sel = 2'h2; #10;
        if ((y === 16'h6c60)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        a = 16'hd3e0; b = 16'h70b2; c = 16'haec1; d = 16'h3ae6; sel = 2'h3; #10;
        if ((y === 16'h3ae6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        a = 16'hda4b; b = 16'h5bff; c = 16'h8274; d = 16'hd5a; sel = 2'h1; #10;
        if ((y === 16'h5bff)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        a = 16'hdb34; b = 16'hf2a1; c = 16'h594b; d = 16'h921c; sel = 2'h1; #10;
        if ((y === 16'hf2a1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        a = 16'hdd44; b = 16'hab76; c = 16'h9348; d = 16'h9777; sel = 2'h2; #10;
        if ((y === 16'h9348)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        a = 16'he16a; b = 16'hf743; c = 16'h918; d = 16'h9a27; sel = 2'h3; #10;
        if ((y === 16'h9a27)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        a = 16'he721; b = 16'he4bd; c = 16'h5d14; d = 16'h6560; sel = 2'h3; #10;
        if ((y === 16'h6560)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        a = 16'hed69; b = 16'hce84; c = 16'h152e; d = 16'h1d1b; sel = 2'h1; #10;
        if ((y === 16'hce84)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        a = 16'hf749; b = 16'h4cb7; c = 16'h2d8f; d = 16'hb53e; sel = 2'h2; #10;
        if ((y === 16'h2d8f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        a = 16'hfbf7; b = 16'h2c4e; c = 16'hbd96; d = 16'h235d; sel = 2'h2; #10;
        if ((y === 16'hbd96)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        a = 16'hffff; b = 16'hffff; c = 16'hffff; d = 16'hffff; sel = 2'h3; #10;
        if ((y === 16'hffff)) begin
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
