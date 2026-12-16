`timescale 1ns/1ps

module tb_mux2to1_8bit;
    reg [7:0] a;
    reg [7:0] b;
    reg sel;
    wire [7:0] y;

    // Instantiate the module under test
    mux2to1_8bit uut (

        .a(a),
        .b(b),
        .sel(sel),
        .y(y)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing mux2to1_8bit...");

        // Test 1
        a = 8'h0; b = 8'h0; sel = 1'b0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        a = 8'h1; b = 8'h55; sel = 1'b1; #10;
        if ((y === 8'h55)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        a = 8'h13; b = 8'hbe; sel = 1'b0; #10;
        if ((y === 8'h13)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        a = 8'h21; b = 8'h83; sel = 1'b0; #10;
        if ((y === 8'h21)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        a = 8'h21; b = 8'h9b; sel = 1'b0; #10;
        if ((y === 8'h21)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        a = 8'h23; b = 8'h94; sel = 1'b1; #10;
        if ((y === 8'h94)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        a = 8'h30; b = 8'hfa; sel = 1'b1; #10;
        if ((y === 8'hfa)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        a = 8'h33; b = 8'h26; sel = 1'b0; #10;
        if ((y === 8'h33)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        a = 8'h33; b = 8'hbf; sel = 1'b0; #10;
        if ((y === 8'h33)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        a = 8'h34; b = 8'h63; sel = 1'b0; #10;
        if ((y === 8'h34)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        a = 8'h36; b = 8'h97; sel = 1'b1; #10;
        if ((y === 8'h97)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        a = 8'h39; b = 8'h63; sel = 1'b1; #10;
        if ((y === 8'h63)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        a = 8'h47; b = 8'hd3; sel = 1'b0; #10;
        if ((y === 8'h47)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        a = 8'h54; b = 8'h57; sel = 1'b1; #10;
        if ((y === 8'h57)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        a = 8'h59; b = 8'ha9; sel = 1'b0; #10;
        if ((y === 8'h59)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        a = 8'h5a; b = 8'hc7; sel = 1'b1; #10;
        if ((y === 8'hc7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        a = 8'h5c; b = 8'h39; sel = 1'b1; #10;
        if ((y === 8'h39)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        a = 8'h5e; b = 8'hc3; sel = 1'b1; #10;
        if ((y === 8'hc3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        a = 8'h67; b = 8'he3; sel = 1'b1; #10;
        if ((y === 8'he3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        a = 8'h69; b = 8'hdc; sel = 1'b0; #10;
        if ((y === 8'h69)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        a = 8'h6f; b = 8'hed; sel = 1'b0; #10;
        if ((y === 8'h6f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        a = 8'h70; b = 8'h25; sel = 1'b1; #10;
        if ((y === 8'h25)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        a = 8'h84; b = 8'he2; sel = 1'b1; #10;
        if ((y === 8'he2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        a = 8'h87; b = 8'ha5; sel = 1'b1; #10;
        if ((y === 8'ha5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        a = 8'h8b; b = 8'h6c; sel = 1'b0; #10;
        if ((y === 8'h8b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        a = 8'h8f; b = 8'hc8; sel = 1'b0; #10;
        if ((y === 8'h8f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        a = 8'h94; b = 8'h9d; sel = 1'b1; #10;
        if ((y === 8'h9d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        a = 8'h9a; b = 8'hf1; sel = 1'b1; #10;
        if ((y === 8'hf1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        a = 8'ha3; b = 8'h44; sel = 1'b1; #10;
        if ((y === 8'h44)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        a = 8'hac; b = 8'h42; sel = 1'b0; #10;
        if ((y === 8'hac)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        a = 8'hb9; b = 8'h97; sel = 1'b0; #10;
        if ((y === 8'hb9)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        a = 8'hc7; b = 8'h3d; sel = 1'b1; #10;
        if ((y === 8'h3d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        a = 8'hcc; b = 8'hff; sel = 1'b0; #10;
        if ((y === 8'hcc)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        a = 8'hcf; b = 8'haa; sel = 1'b0; #10;
        if ((y === 8'hcf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        a = 8'hd2; b = 8'h29; sel = 1'b0; #10;
        if ((y === 8'hd2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        a = 8'hd6; b = 8'hfb; sel = 1'b1; #10;
        if ((y === 8'hfb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        a = 8'hd8; b = 8'h80; sel = 1'b1; #10;
        if ((y === 8'h80)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        a = 8'hd9; b = 8'he7; sel = 1'b1; #10;
        if ((y === 8'he7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        a = 8'hdb; b = 8'h43; sel = 1'b1; #10;
        if ((y === 8'h43)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        a = 8'hdd; b = 8'h3c; sel = 1'b0; #10;
        if ((y === 8'hdd)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        a = 8'he2; b = 8'h5; sel = 1'b0; #10;
        if ((y === 8'he2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        a = 8'he8; b = 8'h46; sel = 1'b0; #10;
        if ((y === 8'he8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        a = 8'he9; b = 8'h1d; sel = 1'b1; #10;
        if ((y === 8'h1d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        a = 8'he9; b = 8'hf6; sel = 1'b0; #10;
        if ((y === 8'he9)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        a = 8'hec; b = 8'h5a; sel = 1'b0; #10;
        if ((y === 8'hec)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        a = 8'hec; b = 8'hee; sel = 1'b1; #10;
        if ((y === 8'hee)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        a = 8'hf1; b = 8'h40; sel = 1'b0; #10;
        if ((y === 8'hf1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        a = 8'hf2; b = 8'h2a; sel = 1'b0; #10;
        if ((y === 8'hf2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        a = 8'hf4; b = 8'h34; sel = 1'b1; #10;
        if ((y === 8'h34)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        a = 8'hf7; b = 8'h16; sel = 1'b0; #10;
        if ((y === 8'hf7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        a = 8'hfc; b = 8'h79; sel = 1'b1; #10;
        if ((y === 8'h79)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        a = 8'hff; b = 8'hff; sel = 1'b1; #10;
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
