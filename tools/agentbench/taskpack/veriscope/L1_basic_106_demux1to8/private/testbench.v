`timescale 1ns/1ps

module tb_demux1to8;
    reg in;
    reg [2:0] sel;
    wire [7:0] y;

    // Instantiate the module under test
    demux1to8 uut (
        .in(in),
        .sel(sel),
        .y(y)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing demux1to8...");

        // Test 1: sel=0, in=0 -> all outputs 0
        in = 1'b0; sel = 3'd0; #10;
        if (y === 8'b00000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: sel=0, in=0, expected y=00000000, got y=%b", y);
        end

        // Test 2: sel=0, in=1 -> y[0]=1
        in = 1'b1; sel = 3'd0; #10;
        if (y === 8'b00000001) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: sel=0, in=1, expected y=00000001, got y=%b", y);
        end

        // Test 3: sel=1, in=0 -> all outputs 0
        in = 1'b0; sel = 3'd1; #10;
        if (y === 8'b00000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: sel=1, in=0, expected y=00000000, got y=%b", y);
        end

        // Test 4: sel=1, in=1 -> y[1]=1
        in = 1'b1; sel = 3'd1; #10;
        if (y === 8'b00000010) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: sel=1, in=1, expected y=00000010, got y=%b", y);
        end

        // Test 5: sel=2, in=0 -> all outputs 0
        in = 1'b0; sel = 3'd2; #10;
        if (y === 8'b00000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: sel=2, in=0, expected y=00000000, got y=%b", y);
        end

        // Test 6: sel=2, in=1 -> y[2]=1
        in = 1'b1; sel = 3'd2; #10;
        if (y === 8'b00000100) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: sel=2, in=1, expected y=00000100, got y=%b", y);
        end

        // Test 7: sel=3, in=0 -> all outputs 0
        in = 1'b0; sel = 3'd3; #10;
        if (y === 8'b00000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: sel=3, in=0, expected y=00000000, got y=%b", y);
        end

        // Test 8: sel=3, in=1 -> y[3]=1
        in = 1'b1; sel = 3'd3; #10;
        if (y === 8'b00001000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: sel=3, in=1, expected y=00001000, got y=%b", y);
        end

        // Test 9: sel=4, in=0 -> all outputs 0
        in = 1'b0; sel = 3'd4; #10;
        if (y === 8'b00000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: sel=4, in=0, expected y=00000000, got y=%b", y);
        end

        // Test 10: sel=4, in=1 -> y[4]=1
        in = 1'b1; sel = 3'd4; #10;
        if (y === 8'b00010000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: sel=4, in=1, expected y=00010000, got y=%b", y);
        end

        // Test 11: sel=5, in=0 -> all outputs 0
        in = 1'b0; sel = 3'd5; #10;
        if (y === 8'b00000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: sel=5, in=0, expected y=00000000, got y=%b", y);
        end

        // Test 12: sel=5, in=1 -> y[5]=1
        in = 1'b1; sel = 3'd5; #10;
        if (y === 8'b00100000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: sel=5, in=1, expected y=00100000, got y=%b", y);
        end

        // Test 13: sel=6, in=0 -> all outputs 0
        in = 1'b0; sel = 3'd6; #10;
        if (y === 8'b00000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: sel=6, in=0, expected y=00000000, got y=%b", y);
        end

        // Test 14: sel=6, in=1 -> y[6]=1
        in = 1'b1; sel = 3'd6; #10;
        if (y === 8'b01000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: sel=6, in=1, expected y=01000000, got y=%b", y);
        end

        // Test 15: sel=7, in=0 -> all outputs 0
        in = 1'b0; sel = 3'd7; #10;
        if (y === 8'b00000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: sel=7, in=0, expected y=00000000, got y=%b", y);
        end

        // Test 16: sel=7, in=1 -> y[7]=1
        in = 1'b1; sel = 3'd7; #10;
        if (y === 8'b10000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: sel=7, in=1, expected y=10000000, got y=%b", y);
        end

        // Test 17: rapid switching sel=3 then sel=5 with in=1
        in = 1'b1; sel = 3'd3; #10;
        if (y === 8'b00001000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: rapid switch sel=3, in=1, got y=%b", y);
        end

        // Test 18: change to sel=5 keeping in=1
        in = 1'b1; sel = 3'd5; #10;
        if (y === 8'b00100000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: rapid switch sel=5, in=1, got y=%b", y);
        end

        // Test 19: toggle in with sel=2
        in = 1'b1; sel = 3'd2; #10;
        if (y === 8'b00000100) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: sel=2 in=1, got y=%b", y);
        end

        // Test 20: then turn off in
        in = 1'b0; sel = 3'd2; #10;
        if (y === 8'b00000000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: sel=2 in=0, got y=%b", y);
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
