`timescale 1ns/1ps

module tb_rotate_left_n;
    reg [7:0] in;
    reg [2:0] rot;
    wire [7:0] out;

    // Instantiate the module under test
    rotate_left_n uut (

        .in(in),
        .rot(rot),
        .out(out)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing rotate_left_n...");

        // Test 1
        in = 8'h0; rot = 3'h0; #10;
        if ((out === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        in = 8'h9; rot = 3'h7; #10;
        if ((out === 8'h84)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        in = 8'h15; rot = 3'h1; #10;
        if ((out === 8'h2a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        in = 8'h1a; rot = 3'h7; #10;
        if ((out === 8'hd)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        in = 8'h1d; rot = 3'h3; #10;
        if ((out === 8'he8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        in = 8'h1f; rot = 3'h0; #10;
        if ((out === 8'h1f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        in = 8'h25; rot = 3'h4; #10;
        if ((out === 8'h52)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        in = 8'h2a; rot = 3'h2; #10;
        if ((out === 8'ha8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        in = 8'h31; rot = 3'h0; #10;
        if ((out === 8'h31)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        in = 8'h38; rot = 3'h7; #10;
        if ((out === 8'h1c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        in = 8'h40; rot = 3'h4; #10;
        if ((out === 8'h4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        in = 8'h50; rot = 3'h6; #10;
        if ((out === 8'h14)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        in = 8'h5a; rot = 3'h6; #10;
        if ((out === 8'h96)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        in = 8'h5b; rot = 3'h3; #10;
        if ((out === 8'hda)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        in = 8'h62; rot = 3'h5; #10;
        if ((out === 8'h4c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        in = 8'h62; rot = 3'h6; #10;
        if ((out === 8'h98)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        in = 8'h66; rot = 3'h6; #10;
        if ((out === 8'h99)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        in = 8'h67; rot = 3'h1; #10;
        if ((out === 8'hce)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        in = 8'h6a; rot = 3'h6; #10;
        if ((out === 8'h9a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        in = 8'h6b; rot = 3'h6; #10;
        if ((out === 8'hda)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        in = 8'h70; rot = 3'h2; #10;
        if ((out === 8'hc1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        in = 8'h78; rot = 3'h3; #10;
        if ((out === 8'hc3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        in = 8'h7e; rot = 3'h7; #10;
        if ((out === 8'h3f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        in = 8'h82; rot = 3'h4; #10;
        if ((out === 8'h28)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        in = 8'h87; rot = 3'h0; #10;
        if ((out === 8'h87)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        in = 8'h8d; rot = 3'h3; #10;
        if ((out === 8'h6c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        in = 8'h99; rot = 3'h2; #10;
        if ((out === 8'h66)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        in = 8'h99; rot = 3'h6; #10;
        if ((out === 8'h66)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        in = 8'h9a; rot = 3'h4; #10;
        if ((out === 8'ha9)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        in = 8'h9b; rot = 3'h1; #10;
        if ((out === 8'h37)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        in = 8'ha4; rot = 3'h2; #10;
        if ((out === 8'h92)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        in = 8'ha7; rot = 3'h0; #10;
        if ((out === 8'ha7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        in = 8'hb2; rot = 3'h1; #10;
        if ((out === 8'h65)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        in = 8'hbf; rot = 3'h2; #10;
        if ((out === 8'hfe)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        in = 8'hc0; rot = 3'h0; #10;
        if ((out === 8'hc0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        in = 8'hc1; rot = 3'h6; #10;
        if ((out === 8'h70)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        in = 8'hc2; rot = 3'h2; #10;
        if ((out === 8'hb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        in = 8'hc5; rot = 3'h6; #10;
        if ((out === 8'h71)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        in = 8'hca; rot = 3'h2; #10;
        if ((out === 8'h2b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        in = 8'hca; rot = 3'h5; #10;
        if ((out === 8'h59)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        in = 8'hd0; rot = 3'h2; #10;
        if ((out === 8'h43)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        in = 8'hd2; rot = 3'h5; #10;
        if ((out === 8'h5a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        in = 8'hd7; rot = 3'h1; #10;
        if ((out === 8'haf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        in = 8'hd7; rot = 3'h2; #10;
        if ((out === 8'h5f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        in = 8'hdc; rot = 3'h2; #10;
        if ((out === 8'h73)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        in = 8'hdd; rot = 3'h0; #10;
        if ((out === 8'hdd)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        in = 8'he7; rot = 3'h3; #10;
        if ((out === 8'h3f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        in = 8'hf1; rot = 3'h2; #10;
        if ((out === 8'hc7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        in = 8'hf5; rot = 3'h5; #10;
        if ((out === 8'hbe)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        in = 8'hf7; rot = 3'h7; #10;
        if ((out === 8'hfb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        in = 8'hf8; rot = 3'h0; #10;
        if ((out === 8'hf8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        in = 8'hff; rot = 3'h7; #10;
        if ((out === 8'hff)) begin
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
