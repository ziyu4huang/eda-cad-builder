`timescale 1ns/1ps

module tb_adder16;
    reg [15:0] a;
    reg [15:0] b;
    wire [15:0] sum;

    // Instantiate the module under test
    adder16 uut (

        .a(a),
        .b(b),
        .sum(sum)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing adder16...");

        // Test 1
        a = 16'h0; b = 16'h0; #10;
        if ((sum === 16'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        a = 16'ha88; b = 16'hc547; #10;
        if ((sum === 16'hcfcf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        a = 16'h1775; b = 16'h8999; #10;
        if ((sum === 16'ha10e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        a = 16'h17ed; b = 16'he9ea; #10;
        if ((sum === 16'h1d7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        a = 16'h2cea; b = 16'h8bce; #10;
        if ((sum === 16'hb8b8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        a = 16'h2d3f; b = 16'h52a5; #10;
        if ((sum === 16'h7fe4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        a = 16'h3151; b = 16'h6d57; #10;
        if ((sum === 16'h9ea8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        a = 16'h323e; b = 16'h304b; #10;
        if ((sum === 16'h6289)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        a = 16'h3241; b = 16'h13f5; #10;
        if ((sum === 16'h4636)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        a = 16'h3697; b = 16'h48fb; #10;
        if ((sum === 16'h7f92)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        a = 16'h3cbc; b = 16'h708d; #10;
        if ((sum === 16'had49)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        a = 16'h3ced; b = 16'h9285; #10;
        if ((sum === 16'hcf72)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        a = 16'h4661; b = 16'h2c6f; #10;
        if ((sum === 16'h72d0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        a = 16'h4831; b = 16'h8008; #10;
        if ((sum === 16'hc839)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        a = 16'h48c2; b = 16'h6db5; #10;
        if ((sum === 16'hb677)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        a = 16'h4c7d; b = 16'h3004; #10;
        if ((sum === 16'h7c81)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        a = 16'h4e6b; b = 16'hdcaf; #10;
        if ((sum === 16'h2b1a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        a = 16'h5033; b = 16'he1ec; #10;
        if ((sum === 16'h321f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        a = 16'h5899; b = 16'hb16a; #10;
        if ((sum === 16'ha03)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        a = 16'h63be; b = 16'hebf6; #10;
        if ((sum === 16'h4fb4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        a = 16'h655e; b = 16'hd83a; #10;
        if ((sum === 16'h3d98)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        a = 16'h6f69; b = 16'h7ba0; #10;
        if ((sum === 16'heb09)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        a = 16'h7269; b = 16'hfa31; #10;
        if ((sum === 16'h6c9a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        a = 16'h72c4; b = 16'ha364; #10;
        if ((sum === 16'h1628)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        a = 16'h762d; b = 16'hd269; #10;
        if ((sum === 16'h4896)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        a = 16'h793d; b = 16'h69d6; #10;
        if ((sum === 16'he313)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        a = 16'h7afb; b = 16'hec32; #10;
        if ((sum === 16'h672d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        a = 16'h7edf; b = 16'hecf3; #10;
        if ((sum === 16'h6bd2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        a = 16'h7f5b; b = 16'hf934; #10;
        if ((sum === 16'h788f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        a = 16'h878c; b = 16'h282b; #10;
        if ((sum === 16'hafb7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        a = 16'h88d0; b = 16'h1757; #10;
        if ((sum === 16'ha027)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        a = 16'h8a42; b = 16'h49e0; #10;
        if ((sum === 16'hd422)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        a = 16'h8b7f; b = 16'h61cf; #10;
        if ((sum === 16'hed4e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        a = 16'h9080; b = 16'h95ab; #10;
        if ((sum === 16'h262b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        a = 16'h9e2c; b = 16'h39d7; #10;
        if ((sum === 16'hd803)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        a = 16'ha559; b = 16'h3734; #10;
        if ((sum === 16'hdc8d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        a = 16'ha687; b = 16'h37c8; #10;
        if ((sum === 16'hde4f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        a = 16'ha8e1; b = 16'h4b58; #10;
        if ((sum === 16'hf439)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        a = 16'hb067; b = 16'h8e93; #10;
        if ((sum === 16'h3efa)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        a = 16'hb503; b = 16'h781b; #10;
        if ((sum === 16'h2d1e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        a = 16'hb952; b = 16'ha8a9; #10;
        if ((sum === 16'h61fb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        a = 16'hc45a; b = 16'h160f; #10;
        if ((sum === 16'hda69)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        a = 16'hc6a2; b = 16'h3579; #10;
        if ((sum === 16'hfc1b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        a = 16'hc7b4; b = 16'h3cf8; #10;
        if ((sum === 16'h4ac)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        a = 16'hccda; b = 16'h8072; #10;
        if ((sum === 16'h4d4c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        a = 16'hd68f; b = 16'h6bbe; #10;
        if ((sum === 16'h424d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        a = 16'hd744; b = 16'h4a80; #10;
        if ((sum === 16'h21c4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        a = 16'hd773; b = 16'h150c; #10;
        if ((sum === 16'hec7f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        a = 16'hd7f8; b = 16'hdebc; #10;
        if ((sum === 16'hb6b4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        a = 16'he053; b = 16'h353b; #10;
        if ((sum === 16'h158e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        a = 16'hf466; b = 16'h8bb1; #10;
        if ((sum === 16'h8017)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        a = 16'hffff; b = 16'hffff; #10;
        if ((sum === 16'hfffe)) begin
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
