`timescale 1ns/1ps

module tb_mux8to1;
    reg in0;
    reg in1;
    reg in2;
    reg in3;
    reg in4;
    reg in5;
    reg in6;
    reg in7;
    reg [2:0] sel;
    wire y;

    // Instantiate the module under test
    mux8to1 uut (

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
        $display("Testing mux8to1...");

        // Test 1
        in0 = 1'b0; in1 = 1'b0; in2 = 1'b0; in3 = 1'b0; in4 = 1'b0; in5 = 1'b0; in6 = 1'b0; in7 = 1'b0; sel = 3'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        in0 = 1'b0; in1 = 1'b0; in2 = 1'b0; in3 = 1'b0; in4 = 1'b1; in5 = 1'b0; in6 = 1'b0; in7 = 1'b0; sel = 3'h6; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        in0 = 1'b0; in1 = 1'b0; in2 = 1'b0; in3 = 1'b0; in4 = 1'b1; in5 = 1'b1; in6 = 1'b1; in7 = 1'b1; sel = 3'h4; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        in0 = 1'b0; in1 = 1'b0; in2 = 1'b0; in3 = 1'b1; in4 = 1'b0; in5 = 1'b0; in6 = 1'b0; in7 = 1'b1; sel = 3'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        in0 = 1'b0; in1 = 1'b0; in2 = 1'b0; in3 = 1'b1; in4 = 1'b0; in5 = 1'b0; in6 = 1'b1; in7 = 1'b0; sel = 3'h6; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        in0 = 1'b0; in1 = 1'b0; in2 = 1'b0; in3 = 1'b1; in4 = 1'b0; in5 = 1'b1; in6 = 1'b1; in7 = 1'b1; sel = 3'h4; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        in0 = 1'b0; in1 = 1'b0; in2 = 1'b0; in3 = 1'b1; in4 = 1'b1; in5 = 1'b0; in6 = 1'b0; in7 = 1'b0; sel = 3'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        in0 = 1'b0; in1 = 1'b0; in2 = 1'b0; in3 = 1'b1; in4 = 1'b1; in5 = 1'b0; in6 = 1'b0; in7 = 1'b1; sel = 3'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        in0 = 1'b0; in1 = 1'b0; in2 = 1'b0; in3 = 1'b1; in4 = 1'b1; in5 = 1'b1; in6 = 1'b1; in7 = 1'b1; sel = 3'h4; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        in0 = 1'b0; in1 = 1'b0; in2 = 1'b1; in3 = 1'b0; in4 = 1'b1; in5 = 1'b1; in6 = 1'b0; in7 = 1'b0; sel = 3'h3; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        in0 = 1'b0; in1 = 1'b0; in2 = 1'b1; in3 = 1'b1; in4 = 1'b0; in5 = 1'b1; in6 = 1'b1; in7 = 1'b0; sel = 3'h2; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        in0 = 1'b0; in1 = 1'b0; in2 = 1'b1; in3 = 1'b1; in4 = 1'b1; in5 = 1'b0; in6 = 1'b0; in7 = 1'b0; sel = 3'h7; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b0; in3 = 1'b0; in4 = 1'b0; in5 = 1'b0; in6 = 1'b1; in7 = 1'b0; sel = 3'h6; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b0; in3 = 1'b0; in4 = 1'b1; in5 = 1'b0; in6 = 1'b0; in7 = 1'b1; sel = 3'h1; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b0; in3 = 1'b0; in4 = 1'b1; in5 = 1'b0; in6 = 1'b1; in7 = 1'b1; sel = 3'h2; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b0; in3 = 1'b0; in4 = 1'b1; in5 = 1'b0; in6 = 1'b1; in7 = 1'b1; sel = 3'h3; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b0; in3 = 1'b0; in4 = 1'b1; in5 = 1'b1; in6 = 1'b0; in7 = 1'b0; sel = 3'h4; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b0; in3 = 1'b1; in4 = 1'b0; in5 = 1'b0; in6 = 1'b0; in7 = 1'b0; sel = 3'h5; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b0; in3 = 1'b1; in4 = 1'b0; in5 = 1'b0; in6 = 1'b1; in7 = 1'b1; sel = 3'h6; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b0; in3 = 1'b1; in4 = 1'b0; in5 = 1'b1; in6 = 1'b0; in7 = 1'b0; sel = 3'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b1; in3 = 1'b0; in4 = 1'b0; in5 = 1'b0; in6 = 1'b0; in7 = 1'b1; sel = 3'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b1; in3 = 1'b0; in4 = 1'b0; in5 = 1'b0; in6 = 1'b0; in7 = 1'b1; sel = 3'h3; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b1; in3 = 1'b0; in4 = 1'b0; in5 = 1'b0; in6 = 1'b1; in7 = 1'b0; sel = 3'h1; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b1; in3 = 1'b0; in4 = 1'b0; in5 = 1'b1; in6 = 1'b0; in7 = 1'b1; sel = 3'h2; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b1; in3 = 1'b0; in4 = 1'b0; in5 = 1'b1; in6 = 1'b0; in7 = 1'b1; sel = 3'h6; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b1; in3 = 1'b0; in4 = 1'b0; in5 = 1'b1; in6 = 1'b1; in7 = 1'b1; sel = 3'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b1; in3 = 1'b0; in4 = 1'b0; in5 = 1'b1; in6 = 1'b1; in7 = 1'b1; sel = 3'h6; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b1; in3 = 1'b0; in4 = 1'b1; in5 = 1'b0; in6 = 1'b0; in7 = 1'b1; sel = 3'h0; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b1; in3 = 1'b0; in4 = 1'b1; in5 = 1'b1; in6 = 1'b1; in7 = 1'b0; sel = 3'h4; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b1; in3 = 1'b1; in4 = 1'b0; in5 = 1'b0; in6 = 1'b1; in7 = 1'b1; sel = 3'h1; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b1; in3 = 1'b1; in4 = 1'b0; in5 = 1'b1; in6 = 1'b1; in7 = 1'b0; sel = 3'h6; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b1; in3 = 1'b1; in4 = 1'b1; in5 = 1'b0; in6 = 1'b1; in7 = 1'b1; sel = 3'h7; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        in0 = 1'b0; in1 = 1'b1; in2 = 1'b1; in3 = 1'b1; in4 = 1'b1; in5 = 1'b1; in6 = 1'b0; in7 = 1'b1; sel = 3'h6; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        in0 = 1'b1; in1 = 1'b0; in2 = 1'b0; in3 = 1'b0; in4 = 1'b1; in5 = 1'b0; in6 = 1'b1; in7 = 1'b0; sel = 3'h3; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        in0 = 1'b1; in1 = 1'b0; in2 = 1'b0; in3 = 1'b0; in4 = 1'b1; in5 = 1'b0; in6 = 1'b1; in7 = 1'b1; sel = 3'h3; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        in0 = 1'b1; in1 = 1'b0; in2 = 1'b0; in3 = 1'b1; in4 = 1'b0; in5 = 1'b1; in6 = 1'b1; in7 = 1'b0; sel = 3'h4; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        in0 = 1'b1; in1 = 1'b0; in2 = 1'b0; in3 = 1'b1; in4 = 1'b1; in5 = 1'b0; in6 = 1'b0; in7 = 1'b1; sel = 3'h1; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        in0 = 1'b1; in1 = 1'b0; in2 = 1'b0; in3 = 1'b1; in4 = 1'b1; in5 = 1'b1; in6 = 1'b0; in7 = 1'b0; sel = 3'h2; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        in0 = 1'b1; in1 = 1'b0; in2 = 1'b1; in3 = 1'b0; in4 = 1'b0; in5 = 1'b0; in6 = 1'b0; in7 = 1'b0; sel = 3'h1; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        in0 = 1'b1; in1 = 1'b0; in2 = 1'b1; in3 = 1'b0; in4 = 1'b0; in5 = 1'b0; in6 = 1'b1; in7 = 1'b0; sel = 3'h0; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        in0 = 1'b1; in1 = 1'b0; in2 = 1'b1; in3 = 1'b0; in4 = 1'b1; in5 = 1'b1; in6 = 1'b0; in7 = 1'b1; sel = 3'h4; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        in0 = 1'b1; in1 = 1'b0; in2 = 1'b1; in3 = 1'b0; in4 = 1'b1; in5 = 1'b1; in6 = 1'b1; in7 = 1'b0; sel = 3'h2; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        in0 = 1'b1; in1 = 1'b0; in2 = 1'b1; in3 = 1'b0; in4 = 1'b1; in5 = 1'b1; in6 = 1'b1; in7 = 1'b0; sel = 3'h7; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        in0 = 1'b1; in1 = 1'b1; in2 = 1'b0; in3 = 1'b0; in4 = 1'b0; in5 = 1'b1; in6 = 1'b1; in7 = 1'b1; sel = 3'h2; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        in0 = 1'b1; in1 = 1'b1; in2 = 1'b0; in3 = 1'b0; in4 = 1'b1; in5 = 1'b1; in6 = 1'b0; in7 = 1'b0; sel = 3'h3; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        in0 = 1'b1; in1 = 1'b1; in2 = 1'b0; in3 = 1'b0; in4 = 1'b1; in5 = 1'b1; in6 = 1'b0; in7 = 1'b1; sel = 3'h0; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        in0 = 1'b1; in1 = 1'b1; in2 = 1'b0; in3 = 1'b1; in4 = 1'b0; in5 = 1'b1; in6 = 1'b0; in7 = 1'b1; sel = 3'h1; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        in0 = 1'b1; in1 = 1'b1; in2 = 1'b0; in3 = 1'b1; in4 = 1'b1; in5 = 1'b0; in6 = 1'b1; in7 = 1'b1; sel = 3'h6; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        in0 = 1'b1; in1 = 1'b1; in2 = 1'b1; in3 = 1'b0; in4 = 1'b0; in5 = 1'b0; in6 = 1'b1; in7 = 1'b0; sel = 3'h0; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        in0 = 1'b1; in1 = 1'b1; in2 = 1'b1; in3 = 1'b0; in4 = 1'b0; in5 = 1'b1; in6 = 1'b0; in7 = 1'b0; sel = 3'h7; #10;
        if ((y === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        in0 = 1'b1; in1 = 1'b1; in2 = 1'b1; in3 = 1'b1; in4 = 1'b1; in5 = 1'b1; in6 = 1'b0; in7 = 1'b1; sel = 3'h5; #10;
        if ((y === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        in0 = 1'b1; in1 = 1'b1; in2 = 1'b1; in3 = 1'b1; in4 = 1'b1; in5 = 1'b1; in6 = 1'b1; in7 = 1'b1; sel = 3'h7; #10;
        if ((y === 1'b1)) begin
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
