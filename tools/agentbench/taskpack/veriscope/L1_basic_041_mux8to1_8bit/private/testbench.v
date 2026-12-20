`timescale 1ns/1ps

module tb_mux8to1_8bit;
    reg [7:0] in0;
    reg [7:0] in1;
    reg [7:0] in2;
    reg [7:0] in3;
    reg [7:0] in4;
    reg [7:0] in5;
    reg [7:0] in6;
    reg [7:0] in7;
    reg [2:0] sel;
    wire [7:0] y;

    // Instantiate the module under test
    mux8to1_8bit uut (

        .in0(in0),
        .in1(in1),
        .in2(in2),
        .in3(in3),
        .in4(in4),
        .in5(in5),
        .in6(in6),
        .in7(in7),
        .sel(sel),
        .y(y)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing mux8to1_8bit...");

        // Test 1
        in0 = 8'h0; in1 = 8'h0; in2 = 8'h0; in3 = 8'h0; in4 = 8'h0; in5 = 8'h0; in6 = 8'h0; in7 = 8'h0; sel = 3'h0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        in0 = 8'h2; in1 = 8'h3b; in2 = 8'h7f; in3 = 8'hc5; in4 = 8'h48; in5 = 8'h51; in6 = 8'h30; in7 = 8'h8e; sel = 3'h7; #10;
        if ((y === 8'h8e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        in0 = 8'ha; in1 = 8'h4d; in2 = 8'hd0; in3 = 8'hc8; in4 = 8'hd3; in5 = 8'h85; in6 = 8'h30; in7 = 8'h66; sel = 3'h4; #10;
        if ((y === 8'hd3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        in0 = 8'hc; in1 = 8'h23; in2 = 8'hb5; in3 = 8'hc6; in4 = 8'hf0; in5 = 8'h6f; in6 = 8'hc9; in7 = 8'h4f; sel = 3'h6; #10;
        if ((y === 8'hc9)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        in0 = 8'h19; in1 = 8'ha5; in2 = 8'hab; in3 = 8'h32; in4 = 8'h84; in5 = 8'hb5; in6 = 8'he2; in7 = 8'h1e; sel = 3'h5; #10;
        if ((y === 8'hb5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        in0 = 8'h1e; in1 = 8'h14; in2 = 8'hc2; in3 = 8'h81; in4 = 8'hc9; in5 = 8'h46; in6 = 8'h84; in7 = 8'h6f; sel = 3'h3; #10;
        if ((y === 8'h81)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        in0 = 8'h2a; in1 = 8'h4c; in2 = 8'h5a; in3 = 8'hd8; in4 = 8'h9c; in5 = 8'h41; in6 = 8'h32; in7 = 8'h13; sel = 3'h6; #10;
        if ((y === 8'h32)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        in0 = 8'h30; in1 = 8'h0; in2 = 8'h8b; in3 = 8'h31; in4 = 8'h9; in5 = 8'hb1; in6 = 8'ha0; in7 = 8'hf1; sel = 3'h0; #10;
        if ((y === 8'h30)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        in0 = 8'h38; in1 = 8'h34; in2 = 8'hbc; in3 = 8'hbe; in4 = 8'h41; in5 = 8'h89; in6 = 8'h1b; in7 = 8'hd9; sel = 3'h4; #10;
        if ((y === 8'h41)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        in0 = 8'h38; in1 = 8'h55; in2 = 8'heb; in3 = 8'h8e; in4 = 8'hbb; in5 = 8'hf9; in6 = 8'hc6; in7 = 8'h3d; sel = 3'h7; #10;
        if ((y === 8'h3d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        in0 = 8'h3b; in1 = 8'hb8; in2 = 8'ha3; in3 = 8'h29; in4 = 8'hc8; in5 = 8'hbe; in6 = 8'hec; in7 = 8'hf1; sel = 3'h3; #10;
        if ((y === 8'h29)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        in0 = 8'h3d; in1 = 8'hd3; in2 = 8'h61; in3 = 8'h38; in4 = 8'h25; in5 = 8'h86; in6 = 8'h19; in7 = 8'hdd; sel = 3'h0; #10;
        if ((y === 8'h3d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        in0 = 8'h47; in1 = 8'h7d; in2 = 8'h71; in3 = 8'h7a; in4 = 8'hc; in5 = 8'h92; in6 = 8'hcb; in7 = 8'h92; sel = 3'h3; #10;
        if ((y === 8'h7a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        in0 = 8'h48; in1 = 8'he0; in2 = 8'hbb; in3 = 8'h5b; in4 = 8'h73; in5 = 8'hf5; in6 = 8'h76; in7 = 8'h9; sel = 3'h2; #10;
        if ((y === 8'hbb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        in0 = 8'h4c; in1 = 8'he; in2 = 8'h44; in3 = 8'h6c; in4 = 8'h7d; in5 = 8'h45; in6 = 8'h3e; in7 = 8'h17; sel = 3'h1; #10;
        if ((y === 8'he)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        in0 = 8'h51; in1 = 8'h73; in2 = 8'hc7; in3 = 8'h36; in4 = 8'h6e; in5 = 8'hb0; in6 = 8'ha6; in7 = 8'he9; sel = 3'h3; #10;
        if ((y === 8'h36)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        in0 = 8'h52; in1 = 8'hf7; in2 = 8'he7; in3 = 8'he1; in4 = 8'hb5; in5 = 8'hd1; in6 = 8'h7e; in7 = 8'h41; sel = 3'h2; #10;
        if ((y === 8'he7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        in0 = 8'h59; in1 = 8'h5; in2 = 8'hc3; in3 = 8'hd; in4 = 8'h29; in5 = 8'h9c; in6 = 8'h42; in7 = 8'h2a; sel = 3'h3; #10;
        if ((y === 8'hd)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        in0 = 8'h60; in1 = 8'ha; in2 = 8'hc4; in3 = 8'h5e; in4 = 8'hdd; in5 = 8'h66; in6 = 8'h85; in7 = 8'h44; sel = 3'h3; #10;
        if ((y === 8'h5e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        in0 = 8'h6c; in1 = 8'hca; in2 = 8'h72; in3 = 8'h52; in4 = 8'h1f; in5 = 8'hd6; in6 = 8'h7e; in7 = 8'h72; sel = 3'h1; #10;
        if ((y === 8'hca)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        in0 = 8'h6f; in1 = 8'h59; in2 = 8'hee; in3 = 8'h80; in4 = 8'hbb; in5 = 8'h16; in6 = 8'he7; in7 = 8'hde; sel = 3'h0; #10;
        if ((y === 8'h6f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        in0 = 8'h6f; in1 = 8'hbf; in2 = 8'h97; in3 = 8'h34; in4 = 8'h8e; in5 = 8'hf; in6 = 8'h89; in7 = 8'he5; sel = 3'h4; #10;
        if ((y === 8'h8e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        in0 = 8'h73; in1 = 8'h55; in2 = 8'hb5; in3 = 8'hf6; in4 = 8'h2d; in5 = 8'heb; in6 = 8'hc5; in7 = 8'heb; sel = 3'h4; #10;
        if ((y === 8'h2d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        in0 = 8'h74; in1 = 8'h82; in2 = 8'he3; in3 = 8'h27; in4 = 8'ha4; in5 = 8'h66; in6 = 8'h5e; in7 = 8'he7; sel = 3'h5; #10;
        if ((y === 8'h66)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        in0 = 8'h75; in1 = 8'hf4; in2 = 8'h34; in3 = 8'h23; in4 = 8'h7f; in5 = 8'h34; in6 = 8'h10; in7 = 8'h99; sel = 3'h4; #10;
        if ((y === 8'h7f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        in0 = 8'h76; in1 = 8'hc8; in2 = 8'hd7; in3 = 8'h8b; in4 = 8'h1e; in5 = 8'h26; in6 = 8'h3c; in7 = 8'h4; sel = 3'h2; #10;
        if ((y === 8'hd7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        in0 = 8'h85; in1 = 8'h74; in2 = 8'hfe; in3 = 8'h31; in4 = 8'h5; in5 = 8'h9f; in6 = 8'h52; in7 = 8'h94; sel = 3'h7; #10;
        if ((y === 8'h94)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        in0 = 8'h89; in1 = 8'h32; in2 = 8'he1; in3 = 8'h7c; in4 = 8'he2; in5 = 8'hff; in6 = 8'h58; in7 = 8'h5d; sel = 3'h5; #10;
        if ((y === 8'hff)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        in0 = 8'h8a; in1 = 8'hfe; in2 = 8'h7c; in3 = 8'hd2; in4 = 8'h39; in5 = 8'h7a; in6 = 8'ha0; in7 = 8'h46; sel = 3'h4; #10;
        if ((y === 8'h39)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        in0 = 8'h93; in1 = 8'hbf; in2 = 8'h70; in3 = 8'hd1; in4 = 8'ha4; in5 = 8'h8; in6 = 8'h61; in7 = 8'he; sel = 3'h0; #10;
        if ((y === 8'h93)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        in0 = 8'h97; in1 = 8'hb0; in2 = 8'h3e; in3 = 8'h7c; in4 = 8'hbc; in5 = 8'h90; in6 = 8'hcf; in7 = 8'ha6; sel = 3'h6; #10;
        if ((y === 8'hcf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        in0 = 8'h9a; in1 = 8'h97; in2 = 8'h63; in3 = 8'h7e; in4 = 8'h1d; in5 = 8'hd0; in6 = 8'h39; in7 = 8'hfe; sel = 3'h4; #10;
        if ((y === 8'h1d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        in0 = 8'ha2; in1 = 8'h97; in2 = 8'h16; in3 = 8'haf; in4 = 8'h2b; in5 = 8'he; in6 = 8'ha0; in7 = 8'hb; sel = 3'h0; #10;
        if ((y === 8'ha2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        in0 = 8'haa; in1 = 8'h54; in2 = 8'h65; in3 = 8'h2f; in4 = 8'h38; in5 = 8'ha7; in6 = 8'h63; in7 = 8'h9e; sel = 3'h2; #10;
        if ((y === 8'h65)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        in0 = 8'hb5; in1 = 8'hcb; in2 = 8'hec; in3 = 8'hb9; in4 = 8'hfa; in5 = 8'h15; in6 = 8'hc1; in7 = 8'he3; sel = 3'h0; #10;
        if ((y === 8'hb5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        in0 = 8'hb8; in1 = 8'h1f; in2 = 8'he9; in3 = 8'hf4; in4 = 8'hb9; in5 = 8'h54; in6 = 8'h5a; in7 = 8'h5a; sel = 3'h0; #10;
        if ((y === 8'hb8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        in0 = 8'hbd; in1 = 8'hd0; in2 = 8'hd7; in3 = 8'h7a; in4 = 8'h44; in5 = 8'h99; in6 = 8'h3a; in7 = 8'ha2; sel = 3'h2; #10;
        if ((y === 8'hd7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        in0 = 8'hc2; in1 = 8'h9; in2 = 8'h61; in3 = 8'he7; in4 = 8'ha6; in5 = 8'h29; in6 = 8'h4a; in7 = 8'hd1; sel = 3'h2; #10;
        if ((y === 8'h61)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        in0 = 8'hc2; in1 = 8'h26; in2 = 8'h96; in3 = 8'hce; in4 = 8'h9d; in5 = 8'h5f; in6 = 8'hc8; in7 = 8'hf9; sel = 3'h5; #10;
        if ((y === 8'h5f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        in0 = 8'hc5; in1 = 8'h1f; in2 = 8'h83; in3 = 8'h21; in4 = 8'h66; in5 = 8'hd0; in6 = 8'hb; in7 = 8'h43; sel = 3'h1; #10;
        if ((y === 8'h1f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        in0 = 8'hcc; in1 = 8'h9; in2 = 8'h4; in3 = 8'h53; in4 = 8'h5c; in5 = 8'h96; in6 = 8'h14; in7 = 8'h75; sel = 3'h2; #10;
        if ((y === 8'h4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        in0 = 8'hce; in1 = 8'h5c; in2 = 8'he; in3 = 8'h54; in4 = 8'ha4; in5 = 8'hf7; in6 = 8'h0; in7 = 8'hea; sel = 3'h2; #10;
        if ((y === 8'he)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        in0 = 8'hd2; in1 = 8'h4b; in2 = 8'hab; in3 = 8'he9; in4 = 8'hfe; in5 = 8'hda; in6 = 8'h36; in7 = 8'hea; sel = 3'h6; #10;
        if ((y === 8'h36)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        in0 = 8'hd7; in1 = 8'hab; in2 = 8'hf2; in3 = 8'hc4; in4 = 8'h8c; in5 = 8'h34; in6 = 8'h73; in7 = 8'hf9; sel = 3'h2; #10;
        if ((y === 8'hf2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        in0 = 8'hde; in1 = 8'h43; in2 = 8'ha; in3 = 8'h7f; in4 = 8'h30; in5 = 8'h13; in6 = 8'hbf; in7 = 8'hbf; sel = 3'h3; #10;
        if ((y === 8'h7f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        in0 = 8'he0; in1 = 8'h19; in2 = 8'hb; in3 = 8'hd6; in4 = 8'h9e; in5 = 8'ha1; in6 = 8'h7d; in7 = 8'h22; sel = 3'h0; #10;
        if ((y === 8'he0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        in0 = 8'he4; in1 = 8'h4f; in2 = 8'hd6; in3 = 8'h13; in4 = 8'hef; in5 = 8'h61; in6 = 8'h5d; in7 = 8'h29; sel = 3'h3; #10;
        if ((y === 8'h13)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        in0 = 8'hea; in1 = 8'h37; in2 = 8'hbd; in3 = 8'h4d; in4 = 8'h34; in5 = 8'h47; in6 = 8'h89; in7 = 8'h40; sel = 3'h1; #10;
        if ((y === 8'h37)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        in0 = 8'hf1; in1 = 8'h8; in2 = 8'h6b; in3 = 8'hd6; in4 = 8'he6; in5 = 8'h2; in6 = 8'hd3; in7 = 8'h58; sel = 3'h3; #10;
        if ((y === 8'hd6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        in0 = 8'hf2; in1 = 8'hfe; in2 = 8'h2c; in3 = 8'h54; in4 = 8'hfc; in5 = 8'h9b; in6 = 8'he9; in7 = 8'h76; sel = 3'h3; #10;
        if ((y === 8'h54)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        in0 = 8'hf8; in1 = 8'h3a; in2 = 8'h8d; in3 = 8'hc8; in4 = 8'ha6; in5 = 8'h39; in6 = 8'h62; in7 = 8'h2e; sel = 3'h2; #10;
        if ((y === 8'h8d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        in0 = 8'hff; in1 = 8'hff; in2 = 8'hff; in3 = 8'hff; in4 = 8'hff; in5 = 8'hff; in6 = 8'hff; in7 = 8'hff; sel = 3'h7; #10;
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
