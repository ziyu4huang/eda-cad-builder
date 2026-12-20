`timescale 1ns/1ps

module tb_seq_det_110;

    reg clk, rst, data_in;
    wire detected;

    seq_det_110 uut(.clk(clk), .rst(rst), .data_in(data_in), .detected(detected));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    // Task to apply one bit and wait for posedge
    task send_bit(input bit_val);
        begin
            data_in = bit_val;
            @(posedge clk);
            #1; // small delay after posedge to let outputs settle
        end
    endtask

    initial begin
        // Reset
        rst = 1; data_in = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;

        // After reset, detected should be 0
        if (detected === 1'b0) begin
            $display("[PASS] detected=0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: detected=%b, expected 0", detected);
            fail_count = fail_count + 1;
        end

        // Send bit stream: 1 1 0 1 1 0 0 1 1 0
        // Pattern "110" should be detected after bits at positions:
        //   bit2 (0 after 11) -> detected at cycle after bit2
        //   bit5 (0 after 11) -> detected at cycle after bit5
        //   bit9 (0 after 11) -> detected at cycle after bit9

        // Bit 0: data_in=1, state should go S0->S1, detected=0
        send_bit(1);
        if (detected === 1'b0) begin
            $display("[PASS] Bit0: detected=0 (seen '1')");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Bit0: detected=%b, expected 0", detected);
            fail_count = fail_count + 1;
        end

        // Bit 1: data_in=1, state S1->S11, detected=0
        send_bit(1);
        if (detected === 1'b0) begin
            $display("[PASS] Bit1: detected=0 (seen '11')");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Bit1: detected=%b, expected 0", detected);
            fail_count = fail_count + 1;
        end

        // Bit 2: data_in=0, state S11->S110, detected=1 (first detection!)
        send_bit(0);
        if (detected === 1'b1) begin
            $display("[PASS] Bit2: detected=1 (pattern '110' found)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Bit2: detected=%b, expected 1", detected);
            fail_count = fail_count + 1;
        end

        // Bit 3: data_in=1, state S110->S1, detected=0
        send_bit(1);
        if (detected === 1'b0) begin
            $display("[PASS] Bit3: detected=0 (after detection, seen '1')");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Bit3: detected=%b, expected 0", detected);
            fail_count = fail_count + 1;
        end

        // Bit 4: data_in=1, state S1->S11, detected=0
        send_bit(1);
        if (detected === 1'b0) begin
            $display("[PASS] Bit4: detected=0 (seen '11')");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Bit4: detected=%b, expected 0", detected);
            fail_count = fail_count + 1;
        end

        // Bit 5: data_in=0, state S11->S110, detected=1 (second detection!)
        send_bit(0);
        if (detected === 1'b1) begin
            $display("[PASS] Bit5: detected=1 (pattern '110' found again)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Bit5: detected=%b, expected 1", detected);
            fail_count = fail_count + 1;
        end

        // Bit 6: data_in=0, state S110->S0, detected=0
        send_bit(0);
        if (detected === 1'b0) begin
            $display("[PASS] Bit6: detected=0 (back to idle)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Bit6: detected=%b, expected 0", detected);
            fail_count = fail_count + 1;
        end

        // Bit 7: data_in=1, state S0->S1, detected=0
        send_bit(1);
        if (detected === 1'b0) begin
            $display("[PASS] Bit7: detected=0 (seen '1')");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Bit7: detected=%b, expected 0", detected);
            fail_count = fail_count + 1;
        end

        // Bit 8: data_in=1, state S1->S11, detected=0
        send_bit(1);
        if (detected === 1'b0) begin
            $display("[PASS] Bit8: detected=0 (seen '11')");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Bit8: detected=%b, expected 0", detected);
            fail_count = fail_count + 1;
        end

        // Bit 9: data_in=0, state S11->S110, detected=1 (third detection!)
        send_bit(0);
        if (detected === 1'b1) begin
            $display("[PASS] Bit9: detected=1 (pattern '110' found third time)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Bit9: detected=%b, expected 1", detected);
            fail_count = fail_count + 1;
        end

        // Test mid-stream reset
        send_bit(1); // go to S1
        send_bit(1); // go to S11
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        if (detected === 1'b0) begin
            $display("[PASS] detected=0 after mid-stream reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After mid-stream reset: detected=%b, expected 0", detected);
            fail_count = fail_count + 1;
        end

        // Verify FSM works after reset: send 110
        send_bit(1);
        send_bit(1);
        send_bit(0);
        if (detected === 1'b1) begin
            $display("[PASS] detected=1 after post-reset '110'");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Post-reset detection: detected=%b, expected 1", detected);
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
