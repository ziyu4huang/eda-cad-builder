`timescale 1ns/1ps

module tb_stack_8x8;

    reg        clk;
    reg        rst;
    reg        push;
    reg        pop;
    reg  [7:0] data_in;
    wire [7:0] data_out;
    wire       full;
    wire       empty;

    stack_8x8 uut (
        .clk(clk),
        .rst(rst),
        .push(push),
        .pop(pop),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    initial clk = 0;
    always #5 clk = ~clk;

    task check;
        input [7:0] exp_data_out;
        input       exp_full;
        input       exp_empty;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            @(posedge clk); #1;
            if (data_out === exp_data_out && full === exp_full && empty === exp_empty) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - data_out=%h(exp %h) full=%b(exp %b) empty=%b(exp %b)",
                         test_num, test_desc, data_out, exp_data_out, full, exp_full, empty, exp_empty);
            end
        end
    endtask

    initial begin
        $display("Testing 8-Deep 8-Bit Stack...");

        rst = 1; push = 0; pop = 0; data_in = 8'h00;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Check reset state
        test_num = test_num + 1;
        if (data_out === 8'h00 && full === 1'b0 && empty === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: reset state - data_out=%h full=%b empty=%b",
                     test_num, data_out, full, empty);
        end

        rst = 0;

        // Push 0xAA
        push = 1; pop = 0; data_in = 8'hAA;
        check(8'hAA, 1'b0, 1'b0, "push AA");

        // Push 0xBB (TOS should be BB)
        data_in = 8'hBB;
        check(8'hBB, 1'b0, 1'b0, "push BB");

        // Push 0xCC
        data_in = 8'hCC;
        check(8'hCC, 1'b0, 1'b0, "push CC");

        // No operation - verify TOS stays CC
        push = 0; pop = 0;
        check(8'hCC, 1'b0, 1'b0, "nop, TOS=CC");

        // Pop - TOS should go back to BB
        push = 0; pop = 1;
        check(8'hBB, 1'b0, 1'b0, "pop, TOS=BB");

        // Pop - TOS = AA
        check(8'hAA, 1'b0, 1'b0, "pop, TOS=AA");

        // Pop - empty
        check(8'h00, 1'b0, 1'b1, "pop, empty");

        // Pop when empty - should stay empty
        check(8'h00, 1'b0, 1'b1, "pop on empty");

        // Push 8 elements to fill the stack
        push = 1; pop = 0;
        data_in = 8'h01;
        check(8'h01, 1'b0, 1'b0, "push 01 (1/8)");

        data_in = 8'h02;
        check(8'h02, 1'b0, 1'b0, "push 02 (2/8)");

        data_in = 8'h03;
        check(8'h03, 1'b0, 1'b0, "push 03 (3/8)");

        data_in = 8'h04;
        check(8'h04, 1'b0, 1'b0, "push 04 (4/8)");

        data_in = 8'h05;
        check(8'h05, 1'b0, 1'b0, "push 05 (5/8)");

        data_in = 8'h06;
        check(8'h06, 1'b0, 1'b0, "push 06 (6/8)");

        data_in = 8'h07;
        check(8'h07, 1'b0, 1'b0, "push 07 (7/8)");

        data_in = 8'h08;
        check(8'h08, 1'b1, 1'b0, "push 08 (full)");

        // Push when full - should be ignored
        data_in = 8'h09;
        check(8'h08, 1'b1, 1'b0, "push on full ignored");

        // Pop from full stack
        push = 0; pop = 1;
        check(8'h07, 1'b0, 1'b0, "pop from full, TOS=07");

        // Simultaneous push and pop (not empty, not full) - replace TOS
        push = 1; pop = 1; data_in = 8'hFF;
        check(8'hFF, 1'b0, 1'b0, "push+pop replace TOS=FF");

        // Verify stack depth unchanged - pop should reveal 06
        push = 0; pop = 1;
        check(8'h06, 1'b0, 1'b0, "pop after replace, TOS=06");

        // Pop remaining elements
        check(8'h05, 1'b0, 1'b0, "pop TOS=05");
        check(8'h04, 1'b0, 1'b0, "pop TOS=04");
        check(8'h03, 1'b0, 1'b0, "pop TOS=03");
        check(8'h02, 1'b0, 1'b0, "pop TOS=02");
        check(8'h01, 1'b0, 1'b0, "pop TOS=01");
        check(8'h00, 1'b0, 1'b1, "pop to empty");

        // push+pop when empty => only push
        push = 1; pop = 1; data_in = 8'h42;
        check(8'h42, 1'b0, 1'b0, "push+pop on empty=>push");

        // Pop to empty again
        push = 0; pop = 1;
        check(8'h00, 1'b0, 1'b1, "pop to empty again");

        // Fill stack again then test push+pop when full => only pop
        push = 1; pop = 0;
        data_in = 8'h10; check(8'h10, 1'b0, 1'b0, "fill 1");
        data_in = 8'h20; check(8'h20, 1'b0, 1'b0, "fill 2");
        data_in = 8'h30; check(8'h30, 1'b0, 1'b0, "fill 3");
        data_in = 8'h40; check(8'h40, 1'b0, 1'b0, "fill 4");
        data_in = 8'h50; check(8'h50, 1'b0, 1'b0, "fill 5");
        data_in = 8'h60; check(8'h60, 1'b0, 1'b0, "fill 6");
        data_in = 8'h70; check(8'h70, 1'b0, 1'b0, "fill 7");
        data_in = 8'h80; check(8'h80, 1'b1, 1'b0, "fill 8 full");

        // push+pop on full => only pop
        push = 1; pop = 1; data_in = 8'hEE;
        check(8'h70, 1'b0, 1'b0, "push+pop on full=>pop");

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $display("=================================");
        $finish;
    end

endmodule
