`timescale 1ns/1ps

module tb_bcd_to_binary;
    reg [7:0] bcd;
    wire [7:0] bin;

    // Instantiate the module under test
    bcd_to_binary uut (

        .bcd(bcd),
        .bin(bin)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing bcd_to_binary...");

        // Test 1
        bcd = 8'h0; #10;
        if ((bin === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        bcd = 8'h1; #10;
        if ((bin === 8'h1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        bcd = 8'h2; #10;
        if ((bin === 8'h2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        bcd = 8'h3; #10;
        if ((bin === 8'h3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        bcd = 8'h4; #10;
        if ((bin === 8'h4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        bcd = 8'h5; #10;
        if ((bin === 8'h5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        bcd = 8'h6; #10;
        if ((bin === 8'h6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        bcd = 8'h7; #10;
        if ((bin === 8'h7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        bcd = 8'h8; #10;
        if ((bin === 8'h8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        bcd = 8'h9; #10;
        if ((bin === 8'h9)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        bcd = 8'ha; #10;
        if ((bin === 8'ha)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        bcd = 8'hb; #10;
        if ((bin === 8'hb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        bcd = 8'hc; #10;
        if ((bin === 8'hc)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        bcd = 8'hd; #10;
        if ((bin === 8'hd)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        bcd = 8'he; #10;
        if ((bin === 8'he)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        bcd = 8'hf; #10;
        if ((bin === 8'hf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        bcd = 8'h10; #10;
        if ((bin === 8'ha)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        bcd = 8'h11; #10;
        if ((bin === 8'hb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        bcd = 8'h12; #10;
        if ((bin === 8'hc)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        bcd = 8'h13; #10;
        if ((bin === 8'hd)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        bcd = 8'h14; #10;
        if ((bin === 8'he)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        bcd = 8'h15; #10;
        if ((bin === 8'hf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        bcd = 8'h16; #10;
        if ((bin === 8'h10)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        bcd = 8'h17; #10;
        if ((bin === 8'h11)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        bcd = 8'h18; #10;
        if ((bin === 8'h12)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        bcd = 8'h19; #10;
        if ((bin === 8'h13)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        bcd = 8'h1a; #10;
        if ((bin === 8'h14)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        bcd = 8'h1b; #10;
        if ((bin === 8'h15)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        bcd = 8'h1c; #10;
        if ((bin === 8'h16)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        bcd = 8'h1d; #10;
        if ((bin === 8'h17)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        bcd = 8'h1e; #10;
        if ((bin === 8'h18)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        bcd = 8'h1f; #10;
        if ((bin === 8'h19)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        bcd = 8'h20; #10;
        if ((bin === 8'h14)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        bcd = 8'h21; #10;
        if ((bin === 8'h15)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        bcd = 8'h22; #10;
        if ((bin === 8'h16)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        bcd = 8'h23; #10;
        if ((bin === 8'h17)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        bcd = 8'h24; #10;
        if ((bin === 8'h18)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        bcd = 8'h25; #10;
        if ((bin === 8'h19)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        bcd = 8'h26; #10;
        if ((bin === 8'h1a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        bcd = 8'h27; #10;
        if ((bin === 8'h1b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        bcd = 8'h28; #10;
        if ((bin === 8'h1c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        bcd = 8'h29; #10;
        if ((bin === 8'h1d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        bcd = 8'h2a; #10;
        if ((bin === 8'h1e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        bcd = 8'h2b; #10;
        if ((bin === 8'h1f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        bcd = 8'h2c; #10;
        if ((bin === 8'h20)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        bcd = 8'h2d; #10;
        if ((bin === 8'h21)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        bcd = 8'h2e; #10;
        if ((bin === 8'h22)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        bcd = 8'h2f; #10;
        if ((bin === 8'h23)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        bcd = 8'h30; #10;
        if ((bin === 8'h1e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        bcd = 8'h31; #10;
        if ((bin === 8'h1f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        bcd = 8'h32; #10;
        if ((bin === 8'h20)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        bcd = 8'h33; #10;
        if ((bin === 8'h21)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 52");
        end
        // Test 53
        bcd = 8'h34; #10;
        if ((bin === 8'h22)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 53");
        end
        // Test 54
        bcd = 8'h35; #10;
        if ((bin === 8'h23)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 54");
        end
        // Test 55
        bcd = 8'h36; #10;
        if ((bin === 8'h24)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 55");
        end
        // Test 56
        bcd = 8'h37; #10;
        if ((bin === 8'h25)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 56");
        end
        // Test 57
        bcd = 8'h38; #10;
        if ((bin === 8'h26)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 57");
        end
        // Test 58
        bcd = 8'h39; #10;
        if ((bin === 8'h27)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 58");
        end
        // Test 59
        bcd = 8'h3a; #10;
        if ((bin === 8'h28)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 59");
        end
        // Test 60
        bcd = 8'h3b; #10;
        if ((bin === 8'h29)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 60");
        end
        // Test 61
        bcd = 8'h3c; #10;
        if ((bin === 8'h2a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 61");
        end
        // Test 62
        bcd = 8'h3d; #10;
        if ((bin === 8'h2b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 62");
        end
        // Test 63
        bcd = 8'h3e; #10;
        if ((bin === 8'h2c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 63");
        end
        // Test 64
        bcd = 8'h3f; #10;
        if ((bin === 8'h2d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 64");
        end
        // Test 65
        bcd = 8'h40; #10;
        if ((bin === 8'h28)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 65");
        end
        // Test 66
        bcd = 8'h41; #10;
        if ((bin === 8'h29)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 66");
        end
        // Test 67
        bcd = 8'h42; #10;
        if ((bin === 8'h2a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 67");
        end
        // Test 68
        bcd = 8'h43; #10;
        if ((bin === 8'h2b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 68");
        end
        // Test 69
        bcd = 8'h44; #10;
        if ((bin === 8'h2c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 69");
        end
        // Test 70
        bcd = 8'h45; #10;
        if ((bin === 8'h2d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 70");
        end
        // Test 71
        bcd = 8'h46; #10;
        if ((bin === 8'h2e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 71");
        end
        // Test 72
        bcd = 8'h47; #10;
        if ((bin === 8'h2f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 72");
        end
        // Test 73
        bcd = 8'h48; #10;
        if ((bin === 8'h30)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 73");
        end
        // Test 74
        bcd = 8'h49; #10;
        if ((bin === 8'h31)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 74");
        end
        // Test 75
        bcd = 8'h4a; #10;
        if ((bin === 8'h32)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 75");
        end
        // Test 76
        bcd = 8'h4b; #10;
        if ((bin === 8'h33)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 76");
        end
        // Test 77
        bcd = 8'h4c; #10;
        if ((bin === 8'h34)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 77");
        end
        // Test 78
        bcd = 8'h4d; #10;
        if ((bin === 8'h35)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 78");
        end
        // Test 79
        bcd = 8'h4e; #10;
        if ((bin === 8'h36)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 79");
        end
        // Test 80
        bcd = 8'h4f; #10;
        if ((bin === 8'h37)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 80");
        end
        // Test 81
        bcd = 8'h50; #10;
        if ((bin === 8'h32)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 81");
        end
        // Test 82
        bcd = 8'h51; #10;
        if ((bin === 8'h33)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 82");
        end
        // Test 83
        bcd = 8'h52; #10;
        if ((bin === 8'h34)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 83");
        end
        // Test 84
        bcd = 8'h53; #10;
        if ((bin === 8'h35)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 84");
        end
        // Test 85
        bcd = 8'h54; #10;
        if ((bin === 8'h36)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 85");
        end
        // Test 86
        bcd = 8'h55; #10;
        if ((bin === 8'h37)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 86");
        end
        // Test 87
        bcd = 8'h56; #10;
        if ((bin === 8'h38)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 87");
        end
        // Test 88
        bcd = 8'h57; #10;
        if ((bin === 8'h39)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 88");
        end
        // Test 89
        bcd = 8'h58; #10;
        if ((bin === 8'h3a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 89");
        end
        // Test 90
        bcd = 8'h59; #10;
        if ((bin === 8'h3b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 90");
        end
        // Test 91
        bcd = 8'h5a; #10;
        if ((bin === 8'h3c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 91");
        end
        // Test 92
        bcd = 8'h5b; #10;
        if ((bin === 8'h3d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 92");
        end
        // Test 93
        bcd = 8'h5c; #10;
        if ((bin === 8'h3e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 93");
        end
        // Test 94
        bcd = 8'h5d; #10;
        if ((bin === 8'h3f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 94");
        end
        // Test 95
        bcd = 8'h5e; #10;
        if ((bin === 8'h40)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 95");
        end
        // Test 96
        bcd = 8'h5f; #10;
        if ((bin === 8'h41)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 96");
        end
        // Test 97
        bcd = 8'h60; #10;
        if ((bin === 8'h3c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 97");
        end
        // Test 98
        bcd = 8'h61; #10;
        if ((bin === 8'h3d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 98");
        end
        // Test 99
        bcd = 8'h62; #10;
        if ((bin === 8'h3e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 99");
        end
        // Test 100
        bcd = 8'h63; #10;
        if ((bin === 8'h3f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 100");
        end
        // Test 101
        bcd = 8'h64; #10;
        if ((bin === 8'h40)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 101");
        end
        // Test 102
        bcd = 8'h65; #10;
        if ((bin === 8'h41)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 102");
        end
        // Test 103
        bcd = 8'h66; #10;
        if ((bin === 8'h42)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 103");
        end
        // Test 104
        bcd = 8'h67; #10;
        if ((bin === 8'h43)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 104");
        end
        // Test 105
        bcd = 8'h68; #10;
        if ((bin === 8'h44)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 105");
        end
        // Test 106
        bcd = 8'h69; #10;
        if ((bin === 8'h45)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 106");
        end
        // Test 107
        bcd = 8'h6a; #10;
        if ((bin === 8'h46)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 107");
        end
        // Test 108
        bcd = 8'h6b; #10;
        if ((bin === 8'h47)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 108");
        end
        // Test 109
        bcd = 8'h6c; #10;
        if ((bin === 8'h48)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 109");
        end
        // Test 110
        bcd = 8'h6d; #10;
        if ((bin === 8'h49)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 110");
        end
        // Test 111
        bcd = 8'h6e; #10;
        if ((bin === 8'h4a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 111");
        end
        // Test 112
        bcd = 8'h6f; #10;
        if ((bin === 8'h4b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 112");
        end
        // Test 113
        bcd = 8'h70; #10;
        if ((bin === 8'h46)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 113");
        end
        // Test 114
        bcd = 8'h71; #10;
        if ((bin === 8'h47)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 114");
        end
        // Test 115
        bcd = 8'h72; #10;
        if ((bin === 8'h48)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 115");
        end
        // Test 116
        bcd = 8'h73; #10;
        if ((bin === 8'h49)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 116");
        end
        // Test 117
        bcd = 8'h74; #10;
        if ((bin === 8'h4a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 117");
        end
        // Test 118
        bcd = 8'h75; #10;
        if ((bin === 8'h4b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 118");
        end
        // Test 119
        bcd = 8'h76; #10;
        if ((bin === 8'h4c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 119");
        end
        // Test 120
        bcd = 8'h77; #10;
        if ((bin === 8'h4d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 120");
        end
        // Test 121
        bcd = 8'h78; #10;
        if ((bin === 8'h4e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 121");
        end
        // Test 122
        bcd = 8'h79; #10;
        if ((bin === 8'h4f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 122");
        end
        // Test 123
        bcd = 8'h7a; #10;
        if ((bin === 8'h50)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 123");
        end
        // Test 124
        bcd = 8'h7b; #10;
        if ((bin === 8'h51)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 124");
        end
        // Test 125
        bcd = 8'h7c; #10;
        if ((bin === 8'h52)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 125");
        end
        // Test 126
        bcd = 8'h7d; #10;
        if ((bin === 8'h53)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 126");
        end
        // Test 127
        bcd = 8'h7e; #10;
        if ((bin === 8'h54)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 127");
        end
        // Test 128
        bcd = 8'h7f; #10;
        if ((bin === 8'h55)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 128");
        end
        // Test 129
        bcd = 8'h80; #10;
        if ((bin === 8'h50)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 129");
        end
        // Test 130
        bcd = 8'h81; #10;
        if ((bin === 8'h51)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 130");
        end
        // Test 131
        bcd = 8'h82; #10;
        if ((bin === 8'h52)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 131");
        end
        // Test 132
        bcd = 8'h83; #10;
        if ((bin === 8'h53)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 132");
        end
        // Test 133
        bcd = 8'h84; #10;
        if ((bin === 8'h54)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 133");
        end
        // Test 134
        bcd = 8'h85; #10;
        if ((bin === 8'h55)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 134");
        end
        // Test 135
        bcd = 8'h86; #10;
        if ((bin === 8'h56)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 135");
        end
        // Test 136
        bcd = 8'h87; #10;
        if ((bin === 8'h57)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 136");
        end
        // Test 137
        bcd = 8'h88; #10;
        if ((bin === 8'h58)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 137");
        end
        // Test 138
        bcd = 8'h89; #10;
        if ((bin === 8'h59)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 138");
        end
        // Test 139
        bcd = 8'h8a; #10;
        if ((bin === 8'h5a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 139");
        end
        // Test 140
        bcd = 8'h8b; #10;
        if ((bin === 8'h5b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 140");
        end
        // Test 141
        bcd = 8'h8c; #10;
        if ((bin === 8'h5c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 141");
        end
        // Test 142
        bcd = 8'h8d; #10;
        if ((bin === 8'h5d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 142");
        end
        // Test 143
        bcd = 8'h8e; #10;
        if ((bin === 8'h5e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 143");
        end
        // Test 144
        bcd = 8'h8f; #10;
        if ((bin === 8'h5f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 144");
        end
        // Test 145
        bcd = 8'h90; #10;
        if ((bin === 8'h5a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 145");
        end
        // Test 146
        bcd = 8'h91; #10;
        if ((bin === 8'h5b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 146");
        end
        // Test 147
        bcd = 8'h92; #10;
        if ((bin === 8'h5c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 147");
        end
        // Test 148
        bcd = 8'h93; #10;
        if ((bin === 8'h5d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 148");
        end
        // Test 149
        bcd = 8'h94; #10;
        if ((bin === 8'h5e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 149");
        end
        // Test 150
        bcd = 8'h95; #10;
        if ((bin === 8'h5f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 150");
        end
        // Test 151
        bcd = 8'h96; #10;
        if ((bin === 8'h60)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 151");
        end
        // Test 152
        bcd = 8'h97; #10;
        if ((bin === 8'h61)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 152");
        end
        // Test 153
        bcd = 8'h98; #10;
        if ((bin === 8'h62)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 153");
        end
        // Test 154
        bcd = 8'h99; #10;
        if ((bin === 8'h63)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 154");
        end
        // Test 155
        bcd = 8'h9a; #10;
        if ((bin === 8'h64)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 155");
        end
        // Test 156
        bcd = 8'h9b; #10;
        if ((bin === 8'h65)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 156");
        end
        // Test 157
        bcd = 8'h9c; #10;
        if ((bin === 8'h66)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 157");
        end
        // Test 158
        bcd = 8'h9d; #10;
        if ((bin === 8'h67)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 158");
        end
        // Test 159
        bcd = 8'h9e; #10;
        if ((bin === 8'h68)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 159");
        end
        // Test 160
        bcd = 8'h9f; #10;
        if ((bin === 8'h69)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 160");
        end
        // Test 161
        bcd = 8'ha0; #10;
        if ((bin === 8'h64)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 161");
        end
        // Test 162
        bcd = 8'ha1; #10;
        if ((bin === 8'h65)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 162");
        end
        // Test 163
        bcd = 8'ha2; #10;
        if ((bin === 8'h66)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 163");
        end
        // Test 164
        bcd = 8'ha3; #10;
        if ((bin === 8'h67)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 164");
        end
        // Test 165
        bcd = 8'ha4; #10;
        if ((bin === 8'h68)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 165");
        end
        // Test 166
        bcd = 8'ha5; #10;
        if ((bin === 8'h69)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 166");
        end
        // Test 167
        bcd = 8'ha6; #10;
        if ((bin === 8'h6a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 167");
        end
        // Test 168
        bcd = 8'ha7; #10;
        if ((bin === 8'h6b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 168");
        end
        // Test 169
        bcd = 8'ha8; #10;
        if ((bin === 8'h6c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 169");
        end
        // Test 170
        bcd = 8'ha9; #10;
        if ((bin === 8'h6d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 170");
        end
        // Test 171
        bcd = 8'haa; #10;
        if ((bin === 8'h6e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 171");
        end
        // Test 172
        bcd = 8'hab; #10;
        if ((bin === 8'h6f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 172");
        end
        // Test 173
        bcd = 8'hac; #10;
        if ((bin === 8'h70)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 173");
        end
        // Test 174
        bcd = 8'had; #10;
        if ((bin === 8'h71)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 174");
        end
        // Test 175
        bcd = 8'hae; #10;
        if ((bin === 8'h72)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 175");
        end
        // Test 176
        bcd = 8'haf; #10;
        if ((bin === 8'h73)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 176");
        end
        // Test 177
        bcd = 8'hb0; #10;
        if ((bin === 8'h6e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 177");
        end
        // Test 178
        bcd = 8'hb1; #10;
        if ((bin === 8'h6f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 178");
        end
        // Test 179
        bcd = 8'hb2; #10;
        if ((bin === 8'h70)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 179");
        end
        // Test 180
        bcd = 8'hb3; #10;
        if ((bin === 8'h71)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 180");
        end
        // Test 181
        bcd = 8'hb4; #10;
        if ((bin === 8'h72)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 181");
        end
        // Test 182
        bcd = 8'hb5; #10;
        if ((bin === 8'h73)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 182");
        end
        // Test 183
        bcd = 8'hb6; #10;
        if ((bin === 8'h74)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 183");
        end
        // Test 184
        bcd = 8'hb7; #10;
        if ((bin === 8'h75)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 184");
        end
        // Test 185
        bcd = 8'hb8; #10;
        if ((bin === 8'h76)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 185");
        end
        // Test 186
        bcd = 8'hb9; #10;
        if ((bin === 8'h77)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 186");
        end
        // Test 187
        bcd = 8'hba; #10;
        if ((bin === 8'h78)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 187");
        end
        // Test 188
        bcd = 8'hbb; #10;
        if ((bin === 8'h79)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 188");
        end
        // Test 189
        bcd = 8'hbc; #10;
        if ((bin === 8'h7a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 189");
        end
        // Test 190
        bcd = 8'hbd; #10;
        if ((bin === 8'h7b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 190");
        end
        // Test 191
        bcd = 8'hbe; #10;
        if ((bin === 8'h7c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 191");
        end
        // Test 192
        bcd = 8'hbf; #10;
        if ((bin === 8'h7d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 192");
        end
        // Test 193
        bcd = 8'hc0; #10;
        if ((bin === 8'h78)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 193");
        end
        // Test 194
        bcd = 8'hc1; #10;
        if ((bin === 8'h79)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 194");
        end
        // Test 195
        bcd = 8'hc2; #10;
        if ((bin === 8'h7a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 195");
        end
        // Test 196
        bcd = 8'hc3; #10;
        if ((bin === 8'h7b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 196");
        end
        // Test 197
        bcd = 8'hc4; #10;
        if ((bin === 8'h7c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 197");
        end
        // Test 198
        bcd = 8'hc5; #10;
        if ((bin === 8'h7d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 198");
        end
        // Test 199
        bcd = 8'hc6; #10;
        if ((bin === 8'h7e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 199");
        end
        // Test 200
        bcd = 8'hc7; #10;
        if ((bin === 8'h7f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 200");
        end
        // Test 201
        bcd = 8'hc8; #10;
        if ((bin === 8'h80)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 201");
        end
        // Test 202
        bcd = 8'hc9; #10;
        if ((bin === 8'h81)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 202");
        end
        // Test 203
        bcd = 8'hca; #10;
        if ((bin === 8'h82)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 203");
        end
        // Test 204
        bcd = 8'hcb; #10;
        if ((bin === 8'h83)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 204");
        end
        // Test 205
        bcd = 8'hcc; #10;
        if ((bin === 8'h84)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 205");
        end
        // Test 206
        bcd = 8'hcd; #10;
        if ((bin === 8'h85)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 206");
        end
        // Test 207
        bcd = 8'hce; #10;
        if ((bin === 8'h86)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 207");
        end
        // Test 208
        bcd = 8'hcf; #10;
        if ((bin === 8'h87)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 208");
        end
        // Test 209
        bcd = 8'hd0; #10;
        if ((bin === 8'h82)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 209");
        end
        // Test 210
        bcd = 8'hd1; #10;
        if ((bin === 8'h83)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 210");
        end
        // Test 211
        bcd = 8'hd2; #10;
        if ((bin === 8'h84)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 211");
        end
        // Test 212
        bcd = 8'hd3; #10;
        if ((bin === 8'h85)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 212");
        end
        // Test 213
        bcd = 8'hd4; #10;
        if ((bin === 8'h86)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 213");
        end
        // Test 214
        bcd = 8'hd5; #10;
        if ((bin === 8'h87)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 214");
        end
        // Test 215
        bcd = 8'hd6; #10;
        if ((bin === 8'h88)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 215");
        end
        // Test 216
        bcd = 8'hd7; #10;
        if ((bin === 8'h89)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 216");
        end
        // Test 217
        bcd = 8'hd8; #10;
        if ((bin === 8'h8a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 217");
        end
        // Test 218
        bcd = 8'hd9; #10;
        if ((bin === 8'h8b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 218");
        end
        // Test 219
        bcd = 8'hda; #10;
        if ((bin === 8'h8c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 219");
        end
        // Test 220
        bcd = 8'hdb; #10;
        if ((bin === 8'h8d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 220");
        end
        // Test 221
        bcd = 8'hdc; #10;
        if ((bin === 8'h8e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 221");
        end
        // Test 222
        bcd = 8'hdd; #10;
        if ((bin === 8'h8f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 222");
        end
        // Test 223
        bcd = 8'hde; #10;
        if ((bin === 8'h90)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 223");
        end
        // Test 224
        bcd = 8'hdf; #10;
        if ((bin === 8'h91)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 224");
        end
        // Test 225
        bcd = 8'he0; #10;
        if ((bin === 8'h8c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 225");
        end
        // Test 226
        bcd = 8'he1; #10;
        if ((bin === 8'h8d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 226");
        end
        // Test 227
        bcd = 8'he2; #10;
        if ((bin === 8'h8e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 227");
        end
        // Test 228
        bcd = 8'he3; #10;
        if ((bin === 8'h8f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 228");
        end
        // Test 229
        bcd = 8'he4; #10;
        if ((bin === 8'h90)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 229");
        end
        // Test 230
        bcd = 8'he5; #10;
        if ((bin === 8'h91)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 230");
        end
        // Test 231
        bcd = 8'he6; #10;
        if ((bin === 8'h92)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 231");
        end
        // Test 232
        bcd = 8'he7; #10;
        if ((bin === 8'h93)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 232");
        end
        // Test 233
        bcd = 8'he8; #10;
        if ((bin === 8'h94)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 233");
        end
        // Test 234
        bcd = 8'he9; #10;
        if ((bin === 8'h95)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 234");
        end
        // Test 235
        bcd = 8'hea; #10;
        if ((bin === 8'h96)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 235");
        end
        // Test 236
        bcd = 8'heb; #10;
        if ((bin === 8'h97)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 236");
        end
        // Test 237
        bcd = 8'hec; #10;
        if ((bin === 8'h98)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 237");
        end
        // Test 238
        bcd = 8'hed; #10;
        if ((bin === 8'h99)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 238");
        end
        // Test 239
        bcd = 8'hee; #10;
        if ((bin === 8'h9a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 239");
        end
        // Test 240
        bcd = 8'hef; #10;
        if ((bin === 8'h9b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 240");
        end
        // Test 241
        bcd = 8'hf0; #10;
        if ((bin === 8'h96)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 241");
        end
        // Test 242
        bcd = 8'hf1; #10;
        if ((bin === 8'h97)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 242");
        end
        // Test 243
        bcd = 8'hf2; #10;
        if ((bin === 8'h98)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 243");
        end
        // Test 244
        bcd = 8'hf3; #10;
        if ((bin === 8'h99)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 244");
        end
        // Test 245
        bcd = 8'hf4; #10;
        if ((bin === 8'h9a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 245");
        end
        // Test 246
        bcd = 8'hf5; #10;
        if ((bin === 8'h9b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 246");
        end
        // Test 247
        bcd = 8'hf6; #10;
        if ((bin === 8'h9c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 247");
        end
        // Test 248
        bcd = 8'hf7; #10;
        if ((bin === 8'h9d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 248");
        end
        // Test 249
        bcd = 8'hf8; #10;
        if ((bin === 8'h9e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 249");
        end
        // Test 250
        bcd = 8'hf9; #10;
        if ((bin === 8'h9f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 250");
        end
        // Test 251
        bcd = 8'hfa; #10;
        if ((bin === 8'ha0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 251");
        end
        // Test 252
        bcd = 8'hfb; #10;
        if ((bin === 8'ha1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 252");
        end
        // Test 253
        bcd = 8'hfc; #10;
        if ((bin === 8'ha2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 253");
        end
        // Test 254
        bcd = 8'hfd; #10;
        if ((bin === 8'ha3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 254");
        end
        // Test 255
        bcd = 8'hfe; #10;
        if ((bin === 8'ha4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 255");
        end
        // Test 256
        bcd = 8'hff; #10;
        if ((bin === 8'ha5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 256");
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
