`timescale 1ns/1ps

module tb_tri_state_mux;
    reg [7:0] a;
    reg [7:0] b;
    reg sel;
    reg en;
    wire [7:0] y;

    // Instantiate the module under test
    tri_state_mux uut (

        .a(a),
        .b(b),
        .sel(sel),
        .en(en),
        .y(y)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing tri_state_mux...");

        // Test 1
        a = 8'h0; b = 8'h0; sel = 1'b0; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        a = 8'h6; b = 8'ha4; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'ha4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        a = 8'h7; b = 8'h69; sel = 1'b1; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        a = 8'hf; b = 8'h50; sel = 1'b1; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        a = 8'h11; b = 8'h6c; sel = 1'b1; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        a = 8'h13; b = 8'he2; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'he2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        a = 8'h1c; b = 8'hb8; sel = 1'b0; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        a = 8'h2b; b = 8'h54; sel = 1'b0; en = 1'b1; #10;
        if ((y === 8'h2b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        a = 8'h34; b = 8'hc8; sel = 1'b0; en = 1'b1; #10;
        if ((y === 8'h34)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        a = 8'h38; b = 8'hdb; sel = 1'b0; en = 1'b1; #10;
        if ((y === 8'h38)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        a = 8'h4e; b = 8'h37; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'h37)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        a = 8'h53; b = 8'hfa; sel = 1'b1; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        a = 8'h54; b = 8'h85; sel = 1'b0; en = 1'b1; #10;
        if ((y === 8'h54)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        a = 8'h62; b = 8'h71; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'h71)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        a = 8'h63; b = 8'h9f; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'h9f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        a = 8'h66; b = 8'ha9; sel = 1'b0; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        a = 8'h68; b = 8'h9; sel = 1'b1; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        a = 8'h68; b = 8'ha5; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'ha5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        a = 8'h6a; b = 8'h92; sel = 1'b0; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        a = 8'h6e; b = 8'hbc; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'hbc)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        a = 8'h7d; b = 8'h91; sel = 1'b0; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        a = 8'h84; b = 8'h53; sel = 1'b1; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        a = 8'h8c; b = 8'h30; sel = 1'b0; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        a = 8'h8c; b = 8'he9; sel = 1'b1; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        a = 8'h8e; b = 8'he1; sel = 1'b1; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        a = 8'h8f; b = 8'he6; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'he6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        a = 8'h93; b = 8'hc5; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'hc5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        a = 8'h98; b = 8'hdb; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'hdb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        a = 8'ha4; b = 8'h82; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'h82)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        a = 8'ha8; b = 8'h7e; sel = 1'b0; en = 1'b1; #10;
        if ((y === 8'ha8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        a = 8'hbc; b = 8'h4c; sel = 1'b1; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        a = 8'hbd; b = 8'h6d; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'h6d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        a = 8'hbe; b = 8'hb6; sel = 1'b0; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        a = 8'hc8; b = 8'h95; sel = 1'b1; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        a = 8'hcd; b = 8'h23; sel = 1'b1; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        a = 8'hce; b = 8'ha2; sel = 1'b0; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        a = 8'hd5; b = 8'hb; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'hb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        a = 8'hd6; b = 8'h87; sel = 1'b0; en = 1'b1; #10;
        if ((y === 8'hd6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        a = 8'hd6; b = 8'h9b; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'h9b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        a = 8'hd7; b = 8'ha0; sel = 1'b0; en = 1'b1; #10;
        if ((y === 8'hd7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        a = 8'hdb; b = 8'hb8; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'hb8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        a = 8'he1; b = 8'h2; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'h2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        a = 8'he4; b = 8'h4e; sel = 1'b0; en = 1'b1; #10;
        if ((y === 8'he4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        a = 8'he4; b = 8'h8b; sel = 1'b0; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        a = 8'he4; b = 8'he4; sel = 1'b1; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        a = 8'hea; b = 8'h4e; sel = 1'b1; en = 1'b1; #10;
        if ((y === 8'h4e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        a = 8'hec; b = 8'ha0; sel = 1'b1; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        a = 8'hee; b = 8'h12; sel = 1'b0; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        a = 8'hef; b = 8'h80; sel = 1'b0; en = 1'b1; #10;
        if ((y === 8'hef)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        a = 8'hf2; b = 8'h91; sel = 1'b0; en = 1'b1; #10;
        if ((y === 8'hf2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        a = 8'hfd; b = 8'h48; sel = 1'b0; en = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        a = 8'hff; b = 8'hff; sel = 1'b1; en = 1'b1; #10;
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
