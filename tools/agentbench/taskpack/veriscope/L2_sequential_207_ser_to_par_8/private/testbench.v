`timescale 1ns/1ps

module tb_ser_to_par_8;

    reg clk, rst, serial_in, start;
    wire [7:0] data_out;
    wire done;

    ser_to_par_8 uut(
        .clk(clk), .rst(rst), .serial_in(serial_in), .start(start),
        .data_out(data_out), .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer i;

    // Task to send one bit (serial_in set before posedge)
    task send_serial_bit(input bit_val);
        begin
            serial_in = bit_val;
            @(posedge clk); #1;
        end
    endtask

    initial begin
        // Reset
        rst = 1; serial_in = 0; start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;

        // After reset
        if (data_out === 8'd0 && done === 1'b0) begin
            $display("[PASS] data_out=0, done=0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: data_out=0x%02h, done=%b", data_out, done);
            fail_count = fail_count + 1;
        end

        // Start capture of 0xA5 = 10100101 (MSB first)
        start = 1;
        serial_in = 0; // this bit should NOT be captured
        @(posedge clk); #1;
        start = 0;

        // Now send 8 bits: 1,0,1,0,0,1,0,1
        send_serial_bit(1); // bit 7
        if (done === 1'b0) begin
            $display("[PASS] done=0 during capture (bit 7)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] done=%b during capture, expected 0", done);
            fail_count = fail_count + 1;
        end

        send_serial_bit(0); // bit 6
        send_serial_bit(1); // bit 5
        send_serial_bit(0); // bit 4
        send_serial_bit(0); // bit 3
        send_serial_bit(1); // bit 2
        send_serial_bit(0); // bit 1

        // Before last bit, done should still be 0
        if (done === 1'b0) begin
            $display("[PASS] done=0 before last bit");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] done=%b before last bit, expected 0", done);
            fail_count = fail_count + 1;
        end

        send_serial_bit(1); // bit 0 - this completes the byte

        // After 8 bits, done should be 1 and data_out should be 0xA5
        if (done === 1'b1) begin
            $display("[PASS] done=1 after 8 bits captured");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] done=%b after 8 bits, expected 1", done);
            fail_count = fail_count + 1;
        end

        if (data_out === 8'hA5) begin
            $display("[PASS] data_out=0xA5 correct");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] data_out=0x%02h, expected 0xA5", data_out);
            fail_count = fail_count + 1;
        end

        // Done should clear next cycle
        @(posedge clk); #1;
        if (done === 1'b0) begin
            $display("[PASS] done=0 one cycle after done pulse");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] done=%b, expected 0 (1-cycle pulse)", done);
            fail_count = fail_count + 1;
        end

        // data_out should hold its value
        if (data_out === 8'hA5) begin
            $display("[PASS] data_out=0xA5 held after done");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] data_out=0x%02h, expected 0xA5 held", data_out);
            fail_count = fail_count + 1;
        end

        // Second byte: 0x3C = 00111100 (MSB first)
        start = 1;
        serial_in = 1; // this bit should NOT be captured
        @(posedge clk); #1;
        start = 0;

        // Send 8 bits: 0,0,1,1,1,1,0,0
        send_serial_bit(0); // bit 7
        send_serial_bit(0); // bit 6
        send_serial_bit(1); // bit 5
        send_serial_bit(1); // bit 4
        send_serial_bit(1); // bit 3
        send_serial_bit(1); // bit 2
        send_serial_bit(0); // bit 1
        send_serial_bit(0); // bit 0

        if (done === 1'b1) begin
            $display("[PASS] done=1 after second byte");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] done=%b after second byte, expected 1", done);
            fail_count = fail_count + 1;
        end

        if (data_out === 8'h3C) begin
            $display("[PASS] data_out=0x3C correct for second byte");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] data_out=0x%02h, expected 0x3C", data_out);
            fail_count = fail_count + 1;
        end

        // Test reset mid-capture
        @(posedge clk); #1;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        send_serial_bit(1);
        send_serial_bit(1);
        send_serial_bit(1);

        rst = 1;
        @(posedge clk); #1;
        rst = 0;

        if (data_out === 8'd0 && done === 1'b0) begin
            $display("[PASS] data_out=0, done=0 after mid-capture reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After mid-capture reset: data_out=0x%02h, done=%b", data_out, done);
            fail_count = fail_count + 1;
        end

        // Verify capture works after reset: 0xFF = 11111111
        start = 1;
        @(posedge clk); #1;
        start = 0;
        for (i = 0; i < 8; i = i + 1) begin
            send_serial_bit(1);
        end

        if (done === 1'b1 && data_out === 8'hFF) begin
            $display("[PASS] Post-reset capture: data_out=0xFF, done=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Post-reset: data_out=0x%02h, done=%b (expected 0xFF, 1)", data_out, done);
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
