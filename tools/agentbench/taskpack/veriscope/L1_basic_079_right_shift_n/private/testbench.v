`timescale 1ns/1ps

module tb_right_shift_n;
    reg [7:0] in;
    reg [2:0] shift;
    wire [7:0] out;

    // Instantiate the module under test
    right_shift_n uut (

        .in(in),
        .shift(shift),
        .out(out)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing right_shift_n...");

        // Test 1
        in = 8'h0; shift = 3'h0; #10;
        if ((out === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        in = 8'h5; shift = 3'h1; #10;
        if ((out === 8'h2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        in = 8'h6; shift = 3'h3; #10;
        if ((out === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        in = 8'h9; shift = 3'h6; #10;
        if ((out === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        in = 8'ha; shift = 3'h6; #10;
        if ((out === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        in = 8'hb; shift = 3'h2; #10;
        if ((out === 8'h2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        in = 8'he; shift = 3'h3; #10;
        if ((out === 8'h1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        in = 8'h1c; shift = 3'h0; #10;
        if ((out === 8'h1c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        in = 8'h1f; shift = 3'h5; #10;
        if ((out === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        in = 8'h24; shift = 3'h4; #10;
        if ((out === 8'h2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        in = 8'h2b; shift = 3'h6; #10;
        if ((out === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        in = 8'h2d; shift = 3'h2; #10;
        if ((out === 8'hb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        in = 8'h37; shift = 3'h7; #10;
        if ((out === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        in = 8'h43; shift = 3'h2; #10;
        if ((out === 8'h10)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        in = 8'h4b; shift = 3'h5; #10;
        if ((out === 8'h2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        in = 8'h4c; shift = 3'h7; #10;
        if ((out === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        in = 8'h50; shift = 3'h7; #10;
        if ((out === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        in = 8'h66; shift = 3'h2; #10;
        if ((out === 8'h19)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        in = 8'h6e; shift = 3'h1; #10;
        if ((out === 8'h37)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        in = 8'h70; shift = 3'h5; #10;
        if ((out === 8'h3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        in = 8'h70; shift = 3'h7; #10;
        if ((out === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        in = 8'h75; shift = 3'h3; #10;
        if ((out === 8'he)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        in = 8'h78; shift = 3'h2; #10;
        if ((out === 8'h1e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        in = 8'h7a; shift = 3'h2; #10;
        if ((out === 8'h1e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        in = 8'h7b; shift = 3'h6; #10;
        if ((out === 8'h1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        in = 8'h7e; shift = 3'h6; #10;
        if ((out === 8'h1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        in = 8'h7f; shift = 3'h1; #10;
        if ((out === 8'h3f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        in = 8'h83; shift = 3'h1; #10;
        if ((out === 8'h41)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        in = 8'h86; shift = 3'h3; #10;
        if ((out === 8'h10)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        in = 8'h8a; shift = 3'h0; #10;
        if ((out === 8'h8a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        in = 8'h93; shift = 3'h1; #10;
        if ((out === 8'h49)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        in = 8'h94; shift = 3'h3; #10;
        if ((out === 8'h12)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        in = 8'ha4; shift = 3'h2; #10;
        if ((out === 8'h29)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        in = 8'hb6; shift = 3'h7; #10;
        if ((out === 8'h1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        in = 8'hb7; shift = 3'h3; #10;
        if ((out === 8'h16)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        in = 8'hb7; shift = 3'h4; #10;
        if ((out === 8'hb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        in = 8'hb8; shift = 3'h4; #10;
        if ((out === 8'hb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        in = 8'hc5; shift = 3'h0; #10;
        if ((out === 8'hc5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        in = 8'hc6; shift = 3'h5; #10;
        if ((out === 8'h6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        in = 8'hcd; shift = 3'h1; #10;
        if ((out === 8'h66)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        in = 8'hcf; shift = 3'h0; #10;
        if ((out === 8'hcf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        in = 8'hcf; shift = 3'h4; #10;
        if ((out === 8'hc)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        in = 8'hd3; shift = 3'h4; #10;
        if ((out === 8'hd)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        in = 8'hd7; shift = 3'h5; #10;
        if ((out === 8'h6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        in = 8'hda; shift = 3'h1; #10;
        if ((out === 8'h6d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        in = 8'hdf; shift = 3'h4; #10;
        if ((out === 8'hd)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        in = 8'he0; shift = 3'h3; #10;
        if ((out === 8'h1c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        in = 8'he8; shift = 3'h1; #10;
        if ((out === 8'h74)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        in = 8'hf1; shift = 3'h4; #10;
        if ((out === 8'hf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        in = 8'hff; shift = 3'h2; #10;
        if ((out === 8'h3f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        in = 8'hff; shift = 3'h7; #10;
        if ((out === 8'h1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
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
