`timescale 1ns/1ps

module tb_zero_detector;
    reg [7:0] a;
    wire is_zero;

    // Instantiate the module under test
    zero_detector uut (

        .a(a),
        .is_zero(is_zero)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing zero_detector...");

        // Test 1
        a = 8'h0; #10;
        if ((is_zero === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        a = 8'h1; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        a = 8'h2; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        a = 8'h3; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        a = 8'h4; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        a = 8'h5; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        a = 8'h6; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        a = 8'h7; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        a = 8'h8; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        a = 8'h9; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        a = 8'ha; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        a = 8'hb; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        a = 8'hc; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        a = 8'hd; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        a = 8'he; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        a = 8'hf; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        a = 8'h10; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        a = 8'h11; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        a = 8'h12; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        a = 8'h13; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        a = 8'h14; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        a = 8'h15; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        a = 8'h16; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        a = 8'h17; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        a = 8'h18; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        a = 8'h19; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        a = 8'h1a; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        a = 8'h1b; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        a = 8'h1c; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        a = 8'h1d; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        a = 8'h1e; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        a = 8'h1f; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        a = 8'h20; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        a = 8'h21; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        a = 8'h22; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        a = 8'h23; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        a = 8'h24; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        a = 8'h25; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        a = 8'h26; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        a = 8'h27; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        a = 8'h28; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        a = 8'h29; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        a = 8'h2a; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        a = 8'h2b; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        a = 8'h2c; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        a = 8'h2d; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        a = 8'h2e; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        a = 8'h2f; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        a = 8'h30; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        a = 8'h31; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        a = 8'h32; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        a = 8'h33; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 52");
        end
        // Test 53
        a = 8'h34; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 53");
        end
        // Test 54
        a = 8'h35; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 54");
        end
        // Test 55
        a = 8'h36; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 55");
        end
        // Test 56
        a = 8'h37; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 56");
        end
        // Test 57
        a = 8'h38; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 57");
        end
        // Test 58
        a = 8'h39; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 58");
        end
        // Test 59
        a = 8'h3a; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 59");
        end
        // Test 60
        a = 8'h3b; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 60");
        end
        // Test 61
        a = 8'h3c; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 61");
        end
        // Test 62
        a = 8'h3d; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 62");
        end
        // Test 63
        a = 8'h3e; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 63");
        end
        // Test 64
        a = 8'h3f; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 64");
        end
        // Test 65
        a = 8'h40; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 65");
        end
        // Test 66
        a = 8'h41; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 66");
        end
        // Test 67
        a = 8'h42; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 67");
        end
        // Test 68
        a = 8'h43; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 68");
        end
        // Test 69
        a = 8'h44; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 69");
        end
        // Test 70
        a = 8'h45; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 70");
        end
        // Test 71
        a = 8'h46; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 71");
        end
        // Test 72
        a = 8'h47; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 72");
        end
        // Test 73
        a = 8'h48; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 73");
        end
        // Test 74
        a = 8'h49; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 74");
        end
        // Test 75
        a = 8'h4a; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 75");
        end
        // Test 76
        a = 8'h4b; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 76");
        end
        // Test 77
        a = 8'h4c; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 77");
        end
        // Test 78
        a = 8'h4d; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 78");
        end
        // Test 79
        a = 8'h4e; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 79");
        end
        // Test 80
        a = 8'h4f; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 80");
        end
        // Test 81
        a = 8'h50; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 81");
        end
        // Test 82
        a = 8'h51; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 82");
        end
        // Test 83
        a = 8'h52; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 83");
        end
        // Test 84
        a = 8'h53; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 84");
        end
        // Test 85
        a = 8'h54; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 85");
        end
        // Test 86
        a = 8'h55; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 86");
        end
        // Test 87
        a = 8'h56; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 87");
        end
        // Test 88
        a = 8'h57; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 88");
        end
        // Test 89
        a = 8'h58; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 89");
        end
        // Test 90
        a = 8'h59; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 90");
        end
        // Test 91
        a = 8'h5a; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 91");
        end
        // Test 92
        a = 8'h5b; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 92");
        end
        // Test 93
        a = 8'h5c; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 93");
        end
        // Test 94
        a = 8'h5d; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 94");
        end
        // Test 95
        a = 8'h5e; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 95");
        end
        // Test 96
        a = 8'h5f; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 96");
        end
        // Test 97
        a = 8'h60; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 97");
        end
        // Test 98
        a = 8'h61; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 98");
        end
        // Test 99
        a = 8'h62; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 99");
        end
        // Test 100
        a = 8'h63; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 100");
        end
        // Test 101
        a = 8'h64; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 101");
        end
        // Test 102
        a = 8'h65; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 102");
        end
        // Test 103
        a = 8'h66; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 103");
        end
        // Test 104
        a = 8'h67; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 104");
        end
        // Test 105
        a = 8'h68; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 105");
        end
        // Test 106
        a = 8'h69; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 106");
        end
        // Test 107
        a = 8'h6a; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 107");
        end
        // Test 108
        a = 8'h6b; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 108");
        end
        // Test 109
        a = 8'h6c; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 109");
        end
        // Test 110
        a = 8'h6d; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 110");
        end
        // Test 111
        a = 8'h6e; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 111");
        end
        // Test 112
        a = 8'h6f; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 112");
        end
        // Test 113
        a = 8'h70; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 113");
        end
        // Test 114
        a = 8'h71; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 114");
        end
        // Test 115
        a = 8'h72; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 115");
        end
        // Test 116
        a = 8'h73; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 116");
        end
        // Test 117
        a = 8'h74; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 117");
        end
        // Test 118
        a = 8'h75; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 118");
        end
        // Test 119
        a = 8'h76; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 119");
        end
        // Test 120
        a = 8'h77; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 120");
        end
        // Test 121
        a = 8'h78; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 121");
        end
        // Test 122
        a = 8'h79; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 122");
        end
        // Test 123
        a = 8'h7a; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 123");
        end
        // Test 124
        a = 8'h7b; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 124");
        end
        // Test 125
        a = 8'h7c; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 125");
        end
        // Test 126
        a = 8'h7d; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 126");
        end
        // Test 127
        a = 8'h7e; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 127");
        end
        // Test 128
        a = 8'h7f; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 128");
        end
        // Test 129
        a = 8'h80; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 129");
        end
        // Test 130
        a = 8'h81; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 130");
        end
        // Test 131
        a = 8'h82; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 131");
        end
        // Test 132
        a = 8'h83; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 132");
        end
        // Test 133
        a = 8'h84; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 133");
        end
        // Test 134
        a = 8'h85; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 134");
        end
        // Test 135
        a = 8'h86; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 135");
        end
        // Test 136
        a = 8'h87; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 136");
        end
        // Test 137
        a = 8'h88; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 137");
        end
        // Test 138
        a = 8'h89; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 138");
        end
        // Test 139
        a = 8'h8a; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 139");
        end
        // Test 140
        a = 8'h8b; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 140");
        end
        // Test 141
        a = 8'h8c; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 141");
        end
        // Test 142
        a = 8'h8d; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 142");
        end
        // Test 143
        a = 8'h8e; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 143");
        end
        // Test 144
        a = 8'h8f; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 144");
        end
        // Test 145
        a = 8'h90; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 145");
        end
        // Test 146
        a = 8'h91; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 146");
        end
        // Test 147
        a = 8'h92; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 147");
        end
        // Test 148
        a = 8'h93; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 148");
        end
        // Test 149
        a = 8'h94; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 149");
        end
        // Test 150
        a = 8'h95; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 150");
        end
        // Test 151
        a = 8'h96; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 151");
        end
        // Test 152
        a = 8'h97; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 152");
        end
        // Test 153
        a = 8'h98; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 153");
        end
        // Test 154
        a = 8'h99; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 154");
        end
        // Test 155
        a = 8'h9a; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 155");
        end
        // Test 156
        a = 8'h9b; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 156");
        end
        // Test 157
        a = 8'h9c; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 157");
        end
        // Test 158
        a = 8'h9d; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 158");
        end
        // Test 159
        a = 8'h9e; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 159");
        end
        // Test 160
        a = 8'h9f; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 160");
        end
        // Test 161
        a = 8'ha0; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 161");
        end
        // Test 162
        a = 8'ha1; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 162");
        end
        // Test 163
        a = 8'ha2; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 163");
        end
        // Test 164
        a = 8'ha3; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 164");
        end
        // Test 165
        a = 8'ha4; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 165");
        end
        // Test 166
        a = 8'ha5; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 166");
        end
        // Test 167
        a = 8'ha6; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 167");
        end
        // Test 168
        a = 8'ha7; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 168");
        end
        // Test 169
        a = 8'ha8; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 169");
        end
        // Test 170
        a = 8'ha9; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 170");
        end
        // Test 171
        a = 8'haa; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 171");
        end
        // Test 172
        a = 8'hab; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 172");
        end
        // Test 173
        a = 8'hac; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 173");
        end
        // Test 174
        a = 8'had; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 174");
        end
        // Test 175
        a = 8'hae; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 175");
        end
        // Test 176
        a = 8'haf; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 176");
        end
        // Test 177
        a = 8'hb0; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 177");
        end
        // Test 178
        a = 8'hb1; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 178");
        end
        // Test 179
        a = 8'hb2; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 179");
        end
        // Test 180
        a = 8'hb3; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 180");
        end
        // Test 181
        a = 8'hb4; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 181");
        end
        // Test 182
        a = 8'hb5; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 182");
        end
        // Test 183
        a = 8'hb6; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 183");
        end
        // Test 184
        a = 8'hb7; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 184");
        end
        // Test 185
        a = 8'hb8; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 185");
        end
        // Test 186
        a = 8'hb9; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 186");
        end
        // Test 187
        a = 8'hba; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 187");
        end
        // Test 188
        a = 8'hbb; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 188");
        end
        // Test 189
        a = 8'hbc; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 189");
        end
        // Test 190
        a = 8'hbd; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 190");
        end
        // Test 191
        a = 8'hbe; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 191");
        end
        // Test 192
        a = 8'hbf; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 192");
        end
        // Test 193
        a = 8'hc0; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 193");
        end
        // Test 194
        a = 8'hc1; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 194");
        end
        // Test 195
        a = 8'hc2; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 195");
        end
        // Test 196
        a = 8'hc3; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 196");
        end
        // Test 197
        a = 8'hc4; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 197");
        end
        // Test 198
        a = 8'hc5; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 198");
        end
        // Test 199
        a = 8'hc6; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 199");
        end
        // Test 200
        a = 8'hc7; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 200");
        end
        // Test 201
        a = 8'hc8; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 201");
        end
        // Test 202
        a = 8'hc9; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 202");
        end
        // Test 203
        a = 8'hca; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 203");
        end
        // Test 204
        a = 8'hcb; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 204");
        end
        // Test 205
        a = 8'hcc; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 205");
        end
        // Test 206
        a = 8'hcd; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 206");
        end
        // Test 207
        a = 8'hce; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 207");
        end
        // Test 208
        a = 8'hcf; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 208");
        end
        // Test 209
        a = 8'hd0; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 209");
        end
        // Test 210
        a = 8'hd1; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 210");
        end
        // Test 211
        a = 8'hd2; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 211");
        end
        // Test 212
        a = 8'hd3; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 212");
        end
        // Test 213
        a = 8'hd4; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 213");
        end
        // Test 214
        a = 8'hd5; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 214");
        end
        // Test 215
        a = 8'hd6; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 215");
        end
        // Test 216
        a = 8'hd7; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 216");
        end
        // Test 217
        a = 8'hd8; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 217");
        end
        // Test 218
        a = 8'hd9; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 218");
        end
        // Test 219
        a = 8'hda; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 219");
        end
        // Test 220
        a = 8'hdb; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 220");
        end
        // Test 221
        a = 8'hdc; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 221");
        end
        // Test 222
        a = 8'hdd; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 222");
        end
        // Test 223
        a = 8'hde; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 223");
        end
        // Test 224
        a = 8'hdf; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 224");
        end
        // Test 225
        a = 8'he0; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 225");
        end
        // Test 226
        a = 8'he1; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 226");
        end
        // Test 227
        a = 8'he2; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 227");
        end
        // Test 228
        a = 8'he3; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 228");
        end
        // Test 229
        a = 8'he4; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 229");
        end
        // Test 230
        a = 8'he5; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 230");
        end
        // Test 231
        a = 8'he6; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 231");
        end
        // Test 232
        a = 8'he7; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 232");
        end
        // Test 233
        a = 8'he8; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 233");
        end
        // Test 234
        a = 8'he9; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 234");
        end
        // Test 235
        a = 8'hea; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 235");
        end
        // Test 236
        a = 8'heb; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 236");
        end
        // Test 237
        a = 8'hec; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 237");
        end
        // Test 238
        a = 8'hed; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 238");
        end
        // Test 239
        a = 8'hee; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 239");
        end
        // Test 240
        a = 8'hef; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 240");
        end
        // Test 241
        a = 8'hf0; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 241");
        end
        // Test 242
        a = 8'hf1; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 242");
        end
        // Test 243
        a = 8'hf2; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 243");
        end
        // Test 244
        a = 8'hf3; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 244");
        end
        // Test 245
        a = 8'hf4; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 245");
        end
        // Test 246
        a = 8'hf5; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 246");
        end
        // Test 247
        a = 8'hf6; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 247");
        end
        // Test 248
        a = 8'hf7; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 248");
        end
        // Test 249
        a = 8'hf8; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 249");
        end
        // Test 250
        a = 8'hf9; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 250");
        end
        // Test 251
        a = 8'hfa; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 251");
        end
        // Test 252
        a = 8'hfb; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 252");
        end
        // Test 253
        a = 8'hfc; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 253");
        end
        // Test 254
        a = 8'hfd; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 254");
        end
        // Test 255
        a = 8'hfe; #10;
        if ((is_zero === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 255");
        end
        // Test 256
        a = 8'hff; #10;
        if ((is_zero === 1'b0)) begin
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
