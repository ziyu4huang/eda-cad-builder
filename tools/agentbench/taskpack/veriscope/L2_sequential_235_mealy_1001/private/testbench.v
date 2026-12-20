`timescale 1ns/1ps

module tb_mealy_1001;

    reg clk, rst, data_in;
    wire detected;

    mealy_1001 uut(.clk(clk), .rst(rst), .data_in(data_in), .detected(detected));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input exp_detected;
        input [255:0] msg;
        begin
            #0; // Allow one delta cycle for combinational settling
            if (detected === exp_detected) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: detected=%b (exp %b)", msg, detected, exp_detected);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // Apply input just after posedge (at +1ns) so it's stable before next posedge
    task apply_bit;
        input bit_val;
        begin
            @(posedge clk);
            #1;
            data_in = bit_val;
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; data_in = 0;
        #20;
        rst = 0;
        #1;
        check(1'b0, "after reset: detected=0");

        // ====== Test 1: Simple "1001" detection ======
        // Feed: 1, 0, 0, 1
        // After bit 1: state S0->S1
        apply_bit(1);
        check(1'b0, "bit=1: no detect (state->S1)");

        // After bit 0: state S1->S2
        apply_bit(0);
        check(1'b0, "bit=0: no detect (state->S2)");

        // After bit 0: state S2->S3
        apply_bit(0);
        check(1'b0, "bit=0: no detect (state->S3)");

        // After bit 1: state S3, data_in=1 => detected!
        apply_bit(1);
        check(1'b1, "bit=1: DETECTED 1001");

        // ====== Test 2: Non-matching sequence ======
        // After detect, state goes to S1. Feed: 1, 1, 0
        apply_bit(1);
        check(1'b0, "bit=1: no detect (S1->S1)");

        apply_bit(1);
        check(1'b0, "bit=1: no detect (S1->S1)");

        apply_bit(0);
        check(1'b0, "bit=0: no detect (S1->S2)");

        // ====== Test 3: Continue to complete another 1001 ======
        // Currently in S2. Feed: 0, 1
        apply_bit(0);
        check(1'b0, "bit=0: no detect (S2->S3)");

        apply_bit(1);
        check(1'b1, "bit=1: DETECTED 1001 again");

        // ====== Test 4: Overlapping detection "10011001" ======
        // After detection, state->S1. We feed 0, 0, 1 to get another 1001
        apply_bit(0);
        check(1'b0, "bit=0: no detect (S1->S2)");

        apply_bit(0);
        check(1'b0, "bit=0: no detect (S2->S3)");

        apply_bit(1);
        check(1'b1, "bit=1: DETECTED overlapping 1001");

        // ====== Test 5: All zeros - no detection ======
        apply_bit(0);
        check(1'b0, "bit=0: no detect (S1->S2... then S3->S0)");

        apply_bit(0);
        check(1'b0, "bit=0: no detect");

        apply_bit(0);
        check(1'b0, "bit=0: no detect");

        // ====== Test 6: Reset in middle of sequence ======
        apply_bit(1);
        check(1'b0, "bit=1: start new seq (->S1)");

        apply_bit(0);
        check(1'b0, "bit=0: (->S2)");

        @(posedge clk);
        #1;
        rst = 1;
        #10;
        rst = 0;
        data_in = 0;
        #1;
        check(1'b0, "after mid-reset: detected=0");

        // ====== Test 7: Full sequence after reset ======
        apply_bit(1);
        check(1'b0, "bit=1: (->S1)");

        apply_bit(0);
        check(1'b0, "bit=0: (->S2)");

        apply_bit(0);
        check(1'b0, "bit=0: (->S3)");

        apply_bit(1);
        check(1'b1, "bit=1: DETECTED 1001 after reset");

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
