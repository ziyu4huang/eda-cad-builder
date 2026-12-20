`timescale 1ns/1ps

module tb_signed_comp_8bit;
    reg [7:0] a;
    reg [7:0] b;
    wire lt;
    wire eq;
    wire gt;

    // Instantiate the module under test
    signed_comp_8bit uut (
        .a(a),
        .b(b),
        .lt(lt),
        .eq(eq),
        .gt(gt)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing signed_comp_8bit...");

        // Test 1: 0 == 0
        a = 8'h00; b = 8'h00; #10;
        if (lt === 1'b0 && eq === 1'b1 && gt === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: a=0,b=0 expected eq=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 2: +5 > +3 (positive > positive)
        a = 8'h05; b = 8'h03; #10;
        if (lt === 1'b0 && eq === 1'b0 && gt === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: a=+5,b=+3 expected gt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 3: +3 < +5 (positive < positive)
        a = 8'h03; b = 8'h05; #10;
        if (lt === 1'b1 && eq === 1'b0 && gt === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: a=+3,b=+5 expected lt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 4: +127 == +127
        a = 8'h7F; b = 8'h7F; #10;
        if (lt === 1'b0 && eq === 1'b1 && gt === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: a=+127,b=+127 expected eq=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 5: -1 < +1 (negative < positive)
        a = 8'hFF; b = 8'h01; #10;
        if (lt === 1'b1 && eq === 1'b0 && gt === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: a=-1,b=+1 expected lt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 6: +1 > -1 (positive > negative)
        a = 8'h01; b = 8'hFF; #10;
        if (lt === 1'b0 && eq === 1'b0 && gt === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: a=+1,b=-1 expected gt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 7: -128 < +127 (min < max)
        a = 8'h80; b = 8'h7F; #10;
        if (lt === 1'b1 && eq === 1'b0 && gt === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: a=-128,b=+127 expected lt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 8: +127 > -128 (max > min)
        a = 8'h7F; b = 8'h80; #10;
        if (lt === 1'b0 && eq === 1'b0 && gt === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: a=+127,b=-128 expected gt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 9: -128 == -128
        a = 8'h80; b = 8'h80; #10;
        if (lt === 1'b0 && eq === 1'b1 && gt === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: a=-128,b=-128 expected eq=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 10: -10 > -20 (negative > negative)
        a = 8'hF6; b = 8'hEC; #10;
        if (lt === 1'b0 && eq === 1'b0 && gt === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: a=-10,b=-20 expected gt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 11: -20 < -10 (negative < negative)
        a = 8'hEC; b = 8'hF6; #10;
        if (lt === 1'b1 && eq === 1'b0 && gt === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: a=-20,b=-10 expected lt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 12: -1 == -1
        a = 8'hFF; b = 8'hFF; #10;
        if (lt === 1'b0 && eq === 1'b1 && gt === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: a=-1,b=-1 expected eq=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 13: 0 > -128
        a = 8'h00; b = 8'h80; #10;
        if (lt === 1'b0 && eq === 1'b0 && gt === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: a=0,b=-128 expected gt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 14: -128 < 0
        a = 8'h80; b = 8'h00; #10;
        if (lt === 1'b1 && eq === 1'b0 && gt === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: a=-128,b=0 expected lt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 15: +50 > -50
        a = 8'h32; b = 8'hCE; #10;
        if (lt === 1'b0 && eq === 1'b0 && gt === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: a=+50,b=-50 expected gt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 16: -50 < +50
        a = 8'hCE; b = 8'h32; #10;
        if (lt === 1'b1 && eq === 1'b0 && gt === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: a=-50,b=+50 expected lt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 17: -1 > -128 (edge: highest negative vs lowest negative)
        a = 8'hFF; b = 8'h80; #10;
        if (lt === 1'b0 && eq === 1'b0 && gt === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: a=-1,b=-128 expected gt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 18: +126 > +125 (adjacent positives)
        a = 8'h7E; b = 8'h7D; #10;
        if (lt === 1'b0 && eq === 1'b0 && gt === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: a=+126,b=+125 expected gt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 19: -127 < -126 (adjacent negatives)
        a = 8'h81; b = 8'h82; #10;
        if (lt === 1'b1 && eq === 1'b0 && gt === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: a=-127,b=-126 expected lt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
        end

        // Test 20: 0 < +127
        a = 8'h00; b = 8'h7F; #10;
        if (lt === 1'b1 && eq === 1'b0 && gt === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: a=0,b=+127 expected lt=1, got lt=%b eq=%b gt=%b", lt, eq, gt);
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
