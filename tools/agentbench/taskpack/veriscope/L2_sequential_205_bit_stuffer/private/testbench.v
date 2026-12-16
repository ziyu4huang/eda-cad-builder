`timescale 1ns/1ps

module tb_bit_stuffer;

    reg clk, rst, data_in, data_valid;
    wire data_out, out_valid, stuffed;

    bit_stuffer uut(
        .clk(clk), .rst(rst), .data_in(data_in), .data_valid(data_valid),
        .data_out(data_out), .out_valid(out_valid), .stuffed(stuffed)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task send_bit(input bit_val);
        begin
            data_in = bit_val;
            data_valid = 1;
            @(posedge clk); #1;
        end
    endtask

    task idle_cycle;
        begin
            data_valid = 0;
            data_in = 0;
            @(posedge clk); #1;
        end
    endtask

    task check_output(input exp_data, input exp_valid, input exp_stuffed, input [79:0] label);
        begin
            if (data_out === exp_data && out_valid === exp_valid && stuffed === exp_stuffed) begin
                $display("[PASS] %0s: data_out=%b, out_valid=%b, stuffed=%b",
                         label, data_out, out_valid, stuffed);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: data_out=%b (exp %b), out_valid=%b (exp %b), stuffed=%b (exp %b)",
                         label, data_out, exp_data, out_valid, exp_valid, stuffed, exp_stuffed);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // Reset
        rst = 1; data_in = 0; data_valid = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;

        // After reset
        check_output(1'b0, 1'b0, 1'b0, "reset");

        // Send 5 ones -> should pass through, then stuff a 0
        // Bit 1: data_in=1
        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "one_1");

        // Bit 2: data_in=1
        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "one_2");

        // Bit 3: data_in=1
        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "one_3");

        // Bit 4: data_in=1
        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "one_4");

        // Bit 5: data_in=1 (5th consecutive 1)
        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "one_5");

        // Next cycle: stuffed 0 should be inserted (input stalled)
        // We present data_in=1 but it should NOT be consumed
        send_bit(1);
        check_output(1'b0, 1'b1, 1'b1, "stuff_0");

        // The bit from above (data_in=1) was stalled, so it gets consumed now
        // Actually, the stalled bit needs to be re-presented.
        // Send 1 again (representing the bit that was stalled)
        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "after_stuff_1");

        // Send a 0 to break the sequence
        send_bit(0);
        check_output(1'b0, 1'b1, 1'b0, "zero_break");

        // Test no stuffing with mixed data: 1,1,0,1,1,1
        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "mix_1");

        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "mix_2");

        send_bit(0);
        check_output(1'b0, 1'b1, 1'b0, "mix_0");

        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "mix_3");

        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "mix_4");

        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "mix_5");

        // Test idle cycle (data_valid=0)
        idle_cycle;
        // data_out register holds its last value (1 from mix_5); out_valid and stuffed clear to 0
        check_output(1'b1, 1'b0, 1'b0, "idle");

        // Test reset mid-stream
        send_bit(1);
        send_bit(1);
        send_bit(1);
        rst = 1;
        @(posedge clk); #1;
        rst = 0;

        check_output(1'b0, 1'b0, 1'b0, "mid_reset");

        // After reset, counter should be 0. Send 5 ones and verify stuff
        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "post_rst_1");

        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "post_rst_2");

        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "post_rst_3");

        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "post_rst_4");

        send_bit(1);
        check_output(1'b1, 1'b1, 1'b0, "post_rst_5");

        // Stuffed 0
        send_bit(1);
        check_output(1'b0, 1'b1, 1'b1, "post_rst_stuff");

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
