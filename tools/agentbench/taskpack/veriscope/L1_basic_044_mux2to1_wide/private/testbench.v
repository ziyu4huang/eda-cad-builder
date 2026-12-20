`timescale 1ns/1ps

module tb_mux2to1_wide;
    reg [15:0] a;
    reg [15:0] b;
    reg sel;
    wire [15:0] y;

    // Instantiate the module under test
    mux2to1_wide uut (

        .a(a),
        .b(b),
        .sel(sel),
        .y(y)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing mux2to1_wide...");

        // Test 1
        a = 16'h0; b = 16'h0; sel = 1'b0; #10;
        if ((y === 16'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        a = 16'hb8; b = 16'h2a6b; sel = 1'b1; #10;
        if ((y === 16'h2a6b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        a = 16'h733; b = 16'hf9df; sel = 1'b0; #10;
        if ((y === 16'h733)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        a = 16'h116a; b = 16'hc47b; sel = 1'b0; #10;
        if ((y === 16'h116a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        a = 16'h13a3; b = 16'hb671; sel = 1'b0; #10;
        if ((y === 16'h13a3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        a = 16'h23fa; b = 16'h7e6b; sel = 1'b0; #10;
        if ((y === 16'h23fa)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        a = 16'h2a39; b = 16'h2a19; sel = 1'b1; #10;
        if ((y === 16'h2a19)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        a = 16'h3208; b = 16'hdb97; sel = 1'b0; #10;
        if ((y === 16'h3208)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        a = 16'h3887; b = 16'hc0a9; sel = 1'b0; #10;
        if ((y === 16'h3887)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        a = 16'h38e2; b = 16'hb490; sel = 1'b0; #10;
        if ((y === 16'h38e2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        a = 16'h4500; b = 16'h8b93; sel = 1'b0; #10;
        if ((y === 16'h4500)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        a = 16'h46f9; b = 16'h662d; sel = 1'b0; #10;
        if ((y === 16'h46f9)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        a = 16'h48b8; b = 16'h100b; sel = 1'b1; #10;
        if ((y === 16'h100b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        a = 16'h4b98; b = 16'h461e; sel = 1'b1; #10;
        if ((y === 16'h461e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        a = 16'h507a; b = 16'hfd55; sel = 1'b0; #10;
        if ((y === 16'h507a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        a = 16'h5e61; b = 16'hcb33; sel = 1'b1; #10;
        if ((y === 16'hcb33)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        a = 16'h6290; b = 16'h5adc; sel = 1'b0; #10;
        if ((y === 16'h6290)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        a = 16'h64b3; b = 16'hc951; sel = 1'b0; #10;
        if ((y === 16'h64b3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        a = 16'h6f96; b = 16'h589a; sel = 1'b1; #10;
        if ((y === 16'h589a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        a = 16'h7163; b = 16'hdac8; sel = 1'b0; #10;
        if ((y === 16'h7163)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        a = 16'h73f2; b = 16'hf43d; sel = 1'b0; #10;
        if ((y === 16'h73f2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        a = 16'h865d; b = 16'h4988; sel = 1'b1; #10;
        if ((y === 16'h4988)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        a = 16'h8736; b = 16'hd854; sel = 1'b1; #10;
        if ((y === 16'hd854)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        a = 16'h8a78; b = 16'h5d6b; sel = 1'b0; #10;
        if ((y === 16'h8a78)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        a = 16'h90cc; b = 16'h421c; sel = 1'b0; #10;
        if ((y === 16'h90cc)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        a = 16'h9351; b = 16'h9794; sel = 1'b1; #10;
        if ((y === 16'h9794)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        a = 16'h9ac8; b = 16'h8dc6; sel = 1'b1; #10;
        if ((y === 16'h8dc6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        a = 16'h9c13; b = 16'h6a7d; sel = 1'b0; #10;
        if ((y === 16'h9c13)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        a = 16'h9d0f; b = 16'h3bbf; sel = 1'b0; #10;
        if ((y === 16'h9d0f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        a = 16'ha10f; b = 16'h46ae; sel = 1'b0; #10;
        if ((y === 16'ha10f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        a = 16'ha234; b = 16'h8c6e; sel = 1'b1; #10;
        if ((y === 16'h8c6e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        a = 16'ha3c0; b = 16'hc49; sel = 1'b1; #10;
        if ((y === 16'hc49)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        a = 16'ha895; b = 16'hbad7; sel = 1'b0; #10;
        if ((y === 16'ha895)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        a = 16'ha9a5; b = 16'h34fb; sel = 1'b1; #10;
        if ((y === 16'h34fb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        a = 16'haaed; b = 16'hc50d; sel = 1'b1; #10;
        if ((y === 16'hc50d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        a = 16'hb503; b = 16'h45bb; sel = 1'b1; #10;
        if ((y === 16'h45bb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        a = 16'hb906; b = 16'h7923; sel = 1'b0; #10;
        if ((y === 16'hb906)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        a = 16'hc1b6; b = 16'h5cce; sel = 1'b1; #10;
        if ((y === 16'h5cce)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        a = 16'hc809; b = 16'h7a4a; sel = 1'b1; #10;
        if ((y === 16'h7a4a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        a = 16'hd656; b = 16'he8fb; sel = 1'b1; #10;
        if ((y === 16'he8fb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        a = 16'hd912; b = 16'hbf6c; sel = 1'b0; #10;
        if ((y === 16'hd912)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        a = 16'hdd60; b = 16'h1296; sel = 1'b1; #10;
        if ((y === 16'h1296)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        a = 16'he112; b = 16'h7a6e; sel = 1'b0; #10;
        if ((y === 16'he112)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        a = 16'he167; b = 16'h888f; sel = 1'b1; #10;
        if ((y === 16'h888f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        a = 16'hedc2; b = 16'h4f88; sel = 1'b1; #10;
        if ((y === 16'h4f88)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        a = 16'hedda; b = 16'h5a69; sel = 1'b1; #10;
        if ((y === 16'h5a69)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        a = 16'hf570; b = 16'h9b0a; sel = 1'b1; #10;
        if ((y === 16'h9b0a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        a = 16'hf706; b = 16'h472a; sel = 1'b0; #10;
        if ((y === 16'hf706)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        a = 16'hf9b4; b = 16'h818a; sel = 1'b1; #10;
        if ((y === 16'h818a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        a = 16'hf9f8; b = 16'h20f5; sel = 1'b1; #10;
        if ((y === 16'h20f5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        a = 16'hfb63; b = 16'h31cc; sel = 1'b1; #10;
        if ((y === 16'h31cc)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        a = 16'hffff; b = 16'hffff; sel = 1'b1; #10;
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
