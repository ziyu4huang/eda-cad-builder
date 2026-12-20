`timescale 1ns/1ps

module tb_falling_edge_det;

    reg clk, rst, signal_in;
    wire edge_out;

    falling_edge_det uut(.clk(clk), .rst(rst), .signal_in(signal_in), .edge_out(edge_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        // Reset
        rst = 1; signal_in = 0;
        #20;
        rst = 0;

        // Cycle 1: signal_in=0, prev=0, edge_out<=~0&0=0
        #10;
        if (edge_out === 1'b0) begin
            $display("[PASS] No edge when signal_in stays 0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no edge, got edge_out=%b", edge_out);
            fail_count = fail_count + 1;
        end

        // Cycle 2: Rising edge 0->1, should NOT trigger. edge_out<=~1&0=0
        signal_in = 1;
        #10;
        if (edge_out === 1'b0) begin
            $display("[PASS] No edge on rising edge (0->1)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no edge on rising edge, got edge_out=%b", edge_out);
            fail_count = fail_count + 1;
        end

        // Cycle 3: signal_in stays 1, prev=1. edge_out<=~1&1=0
        #10;
        if (edge_out === 1'b0) begin
            $display("[PASS] No edge when signal_in stays 1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no edge, got edge_out=%b", edge_out);
            fail_count = fail_count + 1;
        end

        // Cycle 4: Falling edge 1->0, should trigger. edge_out<=~0&1=1
        signal_in = 0;
        #10;
        if (edge_out === 1'b1) begin
            $display("[PASS] Falling edge detected (1->0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected falling edge pulse, got edge_out=%b", edge_out);
            fail_count = fail_count + 1;
        end

        // Cycle 5: signal_in=0, prev=0. edge_out<=~0&0=0. Pulse gone.
        #10;
        if (edge_out === 1'b0) begin
            $display("[PASS] Pulse lasts only one cycle");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Pulse should have ended, got edge_out=%b", edge_out);
            fail_count = fail_count + 1;
        end

        // Cycle 6: signal_in stays 0. No edge.
        #10;
        if (edge_out === 1'b0) begin
            $display("[PASS] No edge when signal_in stays 0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no edge, got edge_out=%b", edge_out);
            fail_count = fail_count + 1;
        end

        // Cycle 7: Go high (0->1). No falling edge. edge_out<=~1&0=0
        signal_in = 1;
        #10;
        if (edge_out === 1'b0) begin
            $display("[PASS] No edge on second rising edge");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no edge, got edge_out=%b", edge_out);
            fail_count = fail_count + 1;
        end

        // Cycle 8: Fall again (1->0). Pulse. edge_out<=~0&1=1
        signal_in = 0;
        #10;
        if (edge_out === 1'b1) begin
            $display("[PASS] Second falling edge detected");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected falling edge pulse, got edge_out=%b", edge_out);
            fail_count = fail_count + 1;
        end

        // Cycle 9: Stays 0. edge_out<=0.
        #10;
        if (edge_out === 1'b0) begin
            $display("[PASS] Pulse cleared after second fall");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no edge, got edge_out=%b", edge_out);
            fail_count = fail_count + 1;
        end

        // Cycle 10: Rapid toggle: rise to 1. edge_out<=0.
        signal_in = 1;
        #10;
        if (edge_out === 1'b0) begin
            $display("[PASS] No edge on rapid rise");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no edge, got edge_out=%b", edge_out);
            fail_count = fail_count + 1;
        end

        // Cycle 11: Rapid toggle: fall to 0. edge_out<=1.
        signal_in = 0;
        #10;
        if (edge_out === 1'b1) begin
            $display("[PASS] Falling edge on rapid toggle");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected falling edge, got edge_out=%b", edge_out);
            fail_count = fail_count + 1;
        end

        // Cycle 12: Rise to 1. edge_out<=0.
        signal_in = 1;
        #10;
        if (edge_out === 1'b0) begin
            $display("[PASS] No edge on rise after rapid fall");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no edge, got edge_out=%b", edge_out);
            fail_count = fail_count + 1;
        end

        // Cycle 13: Fall to 0 again. edge_out<=1.
        signal_in = 0;
        #10;
        if (edge_out === 1'b1) begin
            $display("[PASS] Falling edge on rapid toggle again");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected falling edge, got edge_out=%b", edge_out);
            fail_count = fail_count + 1;
        end

        // Test reset: set signal_in=1, then reset
        signal_in = 1;
        #10;
        // prev=0 from last cycle, signal_in=1. edge_out<=~1&0=0.

        rst = 1;
        #10;
        // rst clears: prev<=0, edge_out<=0
        if (edge_out === 1'b0) begin
            $display("[PASS] edge_out=0 during reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected edge_out=0 during reset, got %b", edge_out);
            fail_count = fail_count + 1;
        end

        // Release reset with signal_in=0 to see if prev=0 prevents false edge
        signal_in = 0;
        rst = 0;
        #10;
        // prev=0 (from reset), signal_in=0. edge_out<=~0&0=0.
        if (edge_out === 1'b0) begin
            $display("[PASS] No false edge after reset with signal_in=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no edge after reset, got edge_out=%b", edge_out);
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
