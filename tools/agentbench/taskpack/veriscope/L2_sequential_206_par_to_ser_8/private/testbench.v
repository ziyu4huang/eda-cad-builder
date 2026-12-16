`timescale 1ns/1ps

module tb_par_to_ser_8;

    reg clk, rst, load;
    reg [7:0] data_in;
    wire serial_out, busy, done;

    par_to_ser_8 uut(
        .clk(clk), .rst(rst), .load(load), .data_in(data_in),
        .serial_out(serial_out), .busy(busy), .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer i;

    // Expected serial bits for 0xA5 = 10100101 (MSB first)
    reg [7:0] expected_bits;
    reg [7:0] received_bits;

    initial begin
        // Reset
        rst = 1; load = 0; data_in = 8'd0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;

        // After reset
        if (busy === 1'b0 && done === 1'b0) begin
            $display("[PASS] busy=0, done=0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: busy=%b, done=%b", busy, done);
            fail_count = fail_count + 1;
        end

        // Load 0xA5 (10100101)
        data_in = 8'hA5;
        load = 1;
        @(posedge clk); #1;
        load = 0;

        // After load, busy should be 1
        if (busy === 1'b1) begin
            $display("[PASS] busy=1 after load");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] busy=%b after load, expected 1", busy);
            fail_count = fail_count + 1;
        end

        // Check first bit (MSB = 1) is on serial_out immediately after load
        expected_bits = 8'hA5;
        if (serial_out === expected_bits[7]) begin
            $display("[PASS] Bit 7 (MSB): serial_out=%b, expected %b", serial_out, expected_bits[7]);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Bit 7: serial_out=%b, expected %b", serial_out, expected_bits[7]);
            fail_count = fail_count + 1;
        end

        // Collect remaining 7 bits (shift happens each posedge)
        received_bits[7] = serial_out;
        for (i = 6; i >= 0; i = i - 1) begin
            @(posedge clk); #1;
            received_bits[i] = serial_out;
            if (serial_out === expected_bits[i]) begin
                $display("[PASS] Bit %0d: serial_out=%b, expected %b", i, serial_out, expected_bits[i]);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] Bit %0d: serial_out=%b, expected %b", i, serial_out, expected_bits[i]);
                fail_count = fail_count + 1;
            end
        end

        // After collecting bit 0, bit_count=1 still. One more posedge triggers
        // the final shift (bit_count: 1->0) which asserts done and clears busy.
        @(posedge clk); #1;

        // After 8 bits, done should pulse
        // done is asserted now (after bit_count went from 1 to 0)
        if (done === 1'b1) begin
            $display("[PASS] done=1 after last bit shifted out");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] done=%b after last bit, expected 1", done);
            fail_count = fail_count + 1;
        end

        if (busy === 1'b0) begin
            $display("[PASS] busy=0 after transmission complete");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] busy=%b, expected 0", busy);
            fail_count = fail_count + 1;
        end

        // Verify received data matches
        if (received_bits === 8'hA5) begin
            $display("[PASS] Full byte 0xA5 received correctly");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Received 0x%02h, expected 0xA5", received_bits);
            fail_count = fail_count + 1;
        end

        // Done should clear next cycle
        @(posedge clk); #1;
        if (done === 1'b0) begin
            $display("[PASS] done=0 one cycle after done pulse");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] done=%b, expected 0 (should be 1-cycle pulse)", done);
            fail_count = fail_count + 1;
        end

        // Load second byte: 0x3C (00111100)
        data_in = 8'h3C;
        load = 1;
        @(posedge clk); #1;
        load = 0;

        expected_bits = 8'h3C;

        if (busy === 1'b1) begin
            $display("[PASS] busy=1 after second load");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] busy=%b after second load", busy);
            fail_count = fail_count + 1;
        end

        // Collect all 8 bits
        received_bits[7] = serial_out;
        for (i = 6; i >= 0; i = i - 1) begin
            @(posedge clk); #1;
            received_bits[i] = serial_out;
        end

        // One more posedge to trigger final shift (bit_count: 1->0) and assert done
        @(posedge clk); #1;

        if (received_bits === 8'h3C) begin
            $display("[PASS] Full byte 0x3C received correctly");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Received 0x%02h, expected 0x3C", received_bits);
            fail_count = fail_count + 1;
        end

        if (done === 1'b1) begin
            $display("[PASS] done=1 after second byte");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] done=%b, expected 1", done);
            fail_count = fail_count + 1;
        end

        // Test reset mid-transmission
        @(posedge clk); #1;
        data_in = 8'hFF;
        load = 1;
        @(posedge clk); #1;
        load = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        rst = 1;
        @(posedge clk); #1;
        rst = 0;

        if (busy === 1'b0 && done === 1'b0) begin
            $display("[PASS] busy=0, done=0 after mid-transmission reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After mid-tx reset: busy=%b, done=%b", busy, done);
            fail_count = fail_count + 1;
        end

        #20;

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
