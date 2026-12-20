`timescale 1ns/1ps

module tb_branch_predictor_2bit;

    reg clk, rst, update, taken;
    wire prediction;
    wire [1:0] state;

    branch_predictor_2bit uut(.clk(clk), .rst(rst), .update(update), .taken(taken),
                              .prediction(prediction), .state(state));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        // Reset
        rst = 1; update = 0; taken = 0;
        #20;
        rst = 0;

        // After reset: state=00, prediction=0
        #10;
        if (state === 2'b00 && prediction === 1'b0) begin
            $display("[PASS] state=00, prediction=0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: state=%b, prediction=%b, expected 00/0", state, prediction);
            fail_count = fail_count + 1;
        end

        // Update with taken=1: 00 -> 01, prediction=0
        update = 1; taken = 1;
        #10;
        if (state === 2'b01 && prediction === 1'b0) begin
            $display("[PASS] state=01, prediction=0 after taken (00->01)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] state=%b, prediction=%b, expected 01/0", state, prediction);
            fail_count = fail_count + 1;
        end

        // Update with taken=1: 01 -> 10, prediction=1
        #10;
        if (state === 2'b10 && prediction === 1'b1) begin
            $display("[PASS] state=10, prediction=1 after taken (01->10)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] state=%b, prediction=%b, expected 10/1", state, prediction);
            fail_count = fail_count + 1;
        end

        // Update with taken=1: 10 -> 11, prediction=1
        #10;
        if (state === 2'b11 && prediction === 1'b1) begin
            $display("[PASS] state=11, prediction=1 after taken (10->11)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] state=%b, prediction=%b, expected 11/1", state, prediction);
            fail_count = fail_count + 1;
        end

        // Update with taken=1: 11 -> 11 (saturate), prediction=1
        #10;
        if (state === 2'b11 && prediction === 1'b1) begin
            $display("[PASS] state=11, prediction=1 after taken (saturate at 11)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] state=%b, prediction=%b, expected 11/1 (saturate)", state, prediction);
            fail_count = fail_count + 1;
        end

        // Update with not-taken: 11 -> 10, prediction=1
        taken = 0;
        #10;
        if (state === 2'b10 && prediction === 1'b1) begin
            $display("[PASS] state=10, prediction=1 after not-taken (11->10)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] state=%b, prediction=%b, expected 10/1", state, prediction);
            fail_count = fail_count + 1;
        end

        // Update with not-taken: 10 -> 01, prediction=0
        #10;
        if (state === 2'b01 && prediction === 1'b0) begin
            $display("[PASS] state=01, prediction=0 after not-taken (10->01)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] state=%b, prediction=%b, expected 01/0", state, prediction);
            fail_count = fail_count + 1;
        end

        // Update with not-taken: 01 -> 00, prediction=0
        #10;
        if (state === 2'b00 && prediction === 1'b0) begin
            $display("[PASS] state=00, prediction=0 after not-taken (01->00)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] state=%b, prediction=%b, expected 00/0", state, prediction);
            fail_count = fail_count + 1;
        end

        // Update with not-taken: 00 -> 00 (saturate), prediction=0
        #10;
        if (state === 2'b00 && prediction === 1'b0) begin
            $display("[PASS] state=00, prediction=0 after not-taken (saturate at 00)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] state=%b, prediction=%b, expected 00/0 (saturate)", state, prediction);
            fail_count = fail_count + 1;
        end

        // Test no update: state should hold at 00
        update = 0; taken = 1;
        #10;
        if (state === 2'b00) begin
            $display("[PASS] state=00 holds with update=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] state=%b, expected 00 (update=0)", state);
            fail_count = fail_count + 1;
        end

        // Another cycle with update=0
        #10;
        if (state === 2'b00) begin
            $display("[PASS] state=00 still holds with update=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] state=%b, expected 00 (update=0)", state);
            fail_count = fail_count + 1;
        end

        // Go to state 10 (weakly taken) with 2 taken updates
        update = 1; taken = 1;
        #10; // 00 -> 01
        #10; // 01 -> 10
        if (state === 2'b10 && prediction === 1'b1) begin
            $display("[PASS] state=10 after two taken updates from 00");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] state=%b, prediction=%b, expected 10/1", state, prediction);
            fail_count = fail_count + 1;
        end

        // From 10, one not-taken goes to 01 (flip prediction)
        taken = 0;
        #10;
        if (state === 2'b01 && prediction === 1'b0) begin
            $display("[PASS] state=01, prediction flipped to 0 from weakly-taken");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] state=%b, prediction=%b, expected 01/0", state, prediction);
            fail_count = fail_count + 1;
        end

        // From 01, one taken goes back to 10 (flip prediction back)
        taken = 1;
        #10;
        if (state === 2'b10 && prediction === 1'b1) begin
            $display("[PASS] state=10, prediction flipped back to 1 from weakly-not-taken");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] state=%b, prediction=%b, expected 10/1", state, prediction);
            fail_count = fail_count + 1;
        end

        // Test reset from non-zero state
        rst = 1;
        #10;
        rst = 0;
        if (state === 2'b00 && prediction === 1'b0) begin
            $display("[PASS] state=00, prediction=0 after mid-operation reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] state=%b, prediction=%b after reset, expected 00/0", state, prediction);
            fail_count = fail_count + 1;
        end

        // Alternating taken/not-taken from 00: 00->01->00->01->00
        update = 1;
        taken = 1; #10; // 00->01
        taken = 0; #10; // 01->00
        taken = 1; #10; // 00->01
        taken = 0; #10; // 01->00
        if (state === 2'b00) begin
            $display("[PASS] state=00 after alternating taken/not-taken pattern");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] state=%b, expected 00 after alternating", state);
            fail_count = fail_count + 1;
        end

        #10;

        // Summary
        $display("-----------------------------");
        $display("Pass: %0d, Fail: %0d", pass_count, fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $finish;
    end

endmodule
