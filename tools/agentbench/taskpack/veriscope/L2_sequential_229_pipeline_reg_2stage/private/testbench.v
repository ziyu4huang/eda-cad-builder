`timescale 1ns/1ps

module tb_pipeline_reg_2stage;

    reg clk, rst;
    reg [7:0] data_in;
    reg valid_in;
    wire [7:0] data_out;
    wire valid_out;

    pipeline_reg_2stage uut(.clk(clk), .rst(rst), .data_in(data_in),
                            .valid_in(valid_in), .data_out(data_out),
                            .valid_out(valid_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] exp_data;
        input exp_valid;
        input [255:0] msg;
        begin
            if (data_out === exp_data && valid_out === exp_valid) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: data_out=%0d (exp %0d), valid_out=%b (exp %b)",
                         msg, data_out, exp_data, valid_out, exp_valid);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; data_in = 8'd0; valid_in = 0;
        #20;
        rst = 0;

        // After reset both stages are 0
        #10;
        check(8'd0, 1'b0, "outputs zero after reset");

        // ====== Test 1: Push single value, verify 2-cycle latency ======
        // Cycle 1: present data_in=8'hAA, valid_in=1
        data_in = 8'hAA; valid_in = 1;
        #10;
        // After cycle 1: stage1=AA/1, stage2=0/0
        check(8'd0, 1'b0, "cycle 1: data not yet at output (1-cycle latency)");

        // Cycle 2: deassert valid_in
        data_in = 8'd0; valid_in = 0;
        #10;
        // After cycle 2: stage1=0/0, stage2=AA/1
        check(8'hAA, 1'b1, "cycle 2: data_out=AA after 2-cycle latency");

        // Cycle 3: both stages shift
        #10;
        // After cycle 3: stage1=0/0, stage2=0/0
        check(8'd0, 1'b0, "cycle 3: data_out clears as pipeline drains");

        // ====== Test 2: Back-to-back pipeline values ======
        // Cycle 4: push 8'h11
        data_in = 8'h11; valid_in = 1;
        #10;
        check(8'd0, 1'b0, "cycle 4: push 11, output still 0");

        // Cycle 5: push 8'h22
        data_in = 8'h22; valid_in = 1;
        #10;
        // stage2 now has what was in stage1 last cycle = 11/1
        check(8'h11, 1'b1, "cycle 5: push 22, output=11 (first pipeline value)");

        // Cycle 6: push 8'h33
        data_in = 8'h33; valid_in = 1;
        #10;
        check(8'h22, 1'b1, "cycle 6: push 33, output=22 (second pipeline value)");

        // Cycle 7: push 8'h44
        data_in = 8'h44; valid_in = 1;
        #10;
        check(8'h33, 1'b1, "cycle 7: push 44, output=33 (third pipeline value)");

        // Cycle 8: stop pushing
        data_in = 8'd0; valid_in = 0;
        #10;
        check(8'h44, 1'b1, "cycle 8: drain, output=44 (fourth pipeline value)");

        // Cycle 9: pipeline fully drained
        #10;
        check(8'd0, 1'b0, "cycle 9: pipeline empty, output=0");

        // ====== Test 3: Reset in the middle of pipeline ======
        data_in = 8'hBB; valid_in = 1;
        #10;
        // stage1=BB/1
        data_in = 8'hCC; valid_in = 1;
        #10;
        // stage2=BB/1, stage1=CC/1 -- but now reset
        check(8'hBB, 1'b1, "pre-reset: output=BB");

        rst = 1;
        #10;
        rst = 0;
        check(8'd0, 1'b0, "reset clears pipeline mid-operation");

        // ====== Test 4: Valid goes low while data changes ======
        data_in = 8'hFF; valid_in = 0;
        #10;
        #10;
        check(8'hFF, 1'b0, "data passes through but valid_out=0");

        // ====== Test 5: Alternating valid ======
        data_in = 8'h55; valid_in = 1;
        #10;
        data_in = 8'h66; valid_in = 0;
        #10;
        check(8'h55, 1'b1, "alternating: output=55 valid=1");

        #10;
        check(8'h66, 1'b0, "alternating: output=66 valid=0");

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
