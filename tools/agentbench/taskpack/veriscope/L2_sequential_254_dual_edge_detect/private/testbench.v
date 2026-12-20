`timescale 1ns/1ps

module tb_dual_edge_detect;

    reg clk, rst, signal_in;
    wire edge_detected;

    dual_edge_detect uut(.clk(clk), .rst(rst), .signal_in(signal_in),
                          .edge_detected(edge_detected));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input exp_edge;
        input [255:0] msg;
        begin
            if (edge_detected === exp_edge) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: edge_detected=%b, expected %b",
                         msg, edge_detected, exp_edge);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; signal_in = 0;
        #20;
        rst = 0;

        // Cycle 1: signal_in=0, prev=0 -> edge=0^0=0
        #10;
        check(1'b0, "no edge: signal stays 0 after reset");

        // Cycle 2: still 0
        #10;
        check(1'b0, "no edge: signal still 0");

        // ====== Test 1: Rising edge (0->1) ======
        signal_in = 1;
        // Cycle 3: prev<=1, edge<=1^0=1
        #10;
        check(1'b1, "rising edge 0->1: edge pulse");

        // Cycle 4: signal stays 1, edge<=1^1=0 (pulse clears)
        #10;
        check(1'b0, "signal stays 1: no edge (pulse cleared)");

        // Cycle 5: still 1
        #10;
        check(1'b0, "signal stays 1: still no edge");

        // ====== Test 2: Falling edge (1->0) ======
        signal_in = 0;
        // Cycle 6: prev<=0, edge<=0^1=1
        #10;
        check(1'b1, "falling edge 1->0: edge pulse");

        // Cycle 7: signal stays 0, edge<=0^0=0
        #10;
        check(1'b0, "signal stays 0: no edge (pulse cleared)");

        // ====== Test 3: Rapid toggles ======
        // Toggle every cycle: should see continuous edge detection
        signal_in = 1;
        #10;
        check(1'b1, "rapid toggle 0->1: edge pulse");

        signal_in = 0;
        #10;
        check(1'b1, "rapid toggle 1->0: edge pulse");

        signal_in = 1;
        #10;
        check(1'b1, "rapid toggle 0->1: edge pulse again");

        signal_in = 0;
        #10;
        check(1'b1, "rapid toggle 1->0: edge pulse again");

        // Stop toggling, hold low
        #10;
        check(1'b0, "stopped toggling, hold low: no edge");

        // ====== Test 4: Single-cycle high pulse ======
        signal_in = 1;
        #10;
        check(1'b1, "single pulse up: edge detected");

        signal_in = 0;
        #10;
        check(1'b1, "single pulse down: edge detected");

        #10;
        check(1'b0, "after pulse: no edge");

        // ====== Test 5: Reset while signal is high ======
        signal_in = 1;
        #10; // edge detected (0->1)
        check(1'b1, "before reset: edge on 0->1");

        rst = 1;
        #10;
        check(1'b0, "during reset: edge cleared");

        rst = 0;
        // signal_in still 1, prev=0 (from reset)
        #10;
        // prev<=1, edge<=1^0=1
        check(1'b1, "after reset with signal_in=1: edge detected (prev was 0)");

        #10;
        // prev=1, edge<=1^1=0
        check(1'b0, "settles: no edge");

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
