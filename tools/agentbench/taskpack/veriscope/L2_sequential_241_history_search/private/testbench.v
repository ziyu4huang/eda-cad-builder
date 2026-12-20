`timescale 1ns/1ps

module tb_history_search;

    reg clk, rst, push;
    reg [7:0] data_in;
    reg [7:0] search_val;
    wire found;
    wire [2:0] position;

    history_search uut(.clk(clk), .rst(rst), .data_in(data_in), .push(push),
                        .search_val(search_val), .found(found), .position(position));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input exp_found;
        input [2:0] exp_pos;
        input [255:0] msg;
        begin
            if (found === exp_found && (exp_found == 0 || position === exp_pos)) begin
                $display("[PASS] %0s: found=%b, pos=%0d", msg, found, position);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: found=%b (exp %b), pos=%0d (exp %0d)",
                         msg, found, exp_found, position, exp_pos);
                fail_count = fail_count + 1;
            end
        end
    endtask

    task push_val;
        input [7:0] val;
        begin
            data_in = val;
            push = 1;
            @(posedge clk); #1;
            push = 0;
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; push = 0; data_in = 8'd0; search_val = 8'd0;
        #20;
        rst = 0;
        #1;

        // After reset, all entries = 0. Search for 0 should find at position 0.
        search_val = 8'd0;
        #1;
        check(1'b1, 3'd0, "after reset: search 0 found at pos 0");

        // Search for non-zero: should not find
        search_val = 8'hAA;
        #1;
        check(1'b0, 3'd0, "after reset: search 0xAA not found");

        // ====== Test 1: Push values and search ======
        push_val(8'h10);  // buf: [10, 0, 0, 0, 0, 0, 0, 0]
        search_val = 8'h10; #1;
        check(1'b1, 3'd0, "push 0x10: found at pos 0");

        push_val(8'h20);  // buf: [20, 10, 0, 0, 0, 0, 0, 0]
        search_val = 8'h20; #1;
        check(1'b1, 3'd0, "push 0x20: found at pos 0");

        search_val = 8'h10; #1;
        check(1'b1, 3'd1, "search 0x10: found at pos 1");

        push_val(8'h30);  // buf: [30, 20, 10, 0, 0, 0, 0, 0]
        push_val(8'h40);  // buf: [40, 30, 20, 10, 0, 0, 0, 0]
        push_val(8'h50);  // buf: [50, 40, 30, 20, 10, 0, 0, 0]

        search_val = 8'h50; #1;
        check(1'b1, 3'd0, "search 0x50: found at pos 0");

        search_val = 8'h30; #1;
        check(1'b1, 3'd2, "search 0x30: found at pos 2");

        search_val = 8'h10; #1;
        check(1'b1, 3'd4, "search 0x10: found at pos 4");

        // ====== Test 2: Search for non-existent value ======
        search_val = 8'hFF; #1;
        check(1'b0, 3'd0, "search 0xFF: not found");

        search_val = 8'h99; #1;
        check(1'b0, 3'd0, "search 0x99: not found");

        // ====== Test 3: Fill all 8 entries ======
        push_val(8'h60);  // buf: [60, 50, 40, 30, 20, 10, 0, 0]
        push_val(8'h70);  // buf: [70, 60, 50, 40, 30, 20, 10, 0]
        push_val(8'h80);  // buf: [80, 70, 60, 50, 40, 30, 20, 10]

        search_val = 8'h80; #1;
        check(1'b1, 3'd0, "full buf: 0x80 at pos 0");

        search_val = 8'h10; #1;
        check(1'b1, 3'd7, "full buf: 0x10 at pos 7");

        search_val = 8'h50; #1;
        check(1'b1, 3'd3, "full buf: 0x50 at pos 3");

        // ====== Test 4: Push one more (oldest drops off) ======
        push_val(8'h90);  // buf: [90, 80, 70, 60, 50, 40, 30, 20]
        // 0x10 should now be gone

        search_val = 8'h10; #1;
        check(1'b0, 3'd0, "0x10 dropped off: not found");

        search_val = 8'h90; #1;
        check(1'b1, 3'd0, "0x90 at pos 0");

        search_val = 8'h20; #1;
        check(1'b1, 3'd7, "0x20 at pos 7 (oldest)");

        // ====== Test 5: Duplicate values (find nearest) ======
        push_val(8'h50);  // buf: [50, 90, 80, 70, 60, 50, 40, 30]
        // 0x50 exists at pos 0 and pos 5

        search_val = 8'h50; #1;
        check(1'b1, 3'd0, "duplicate 0x50: found at pos 0 (nearest)");

        // ====== Test 6: Reset clears buffer ======
        rst = 1;
        @(posedge clk); #1;
        rst = 0;

        search_val = 8'h50; #1;
        check(1'b0, 3'd0, "after reset: 0x50 not found");

        search_val = 8'd0; #1;
        check(1'b1, 3'd0, "after reset: 0 found at pos 0");

        // ====== Test 7: No push, buffer holds ======
        push_val(8'hAB);
        search_val = 8'hAB; #1;
        check(1'b1, 3'd0, "push 0xAB: found at pos 0");

        // No push for 2 cycles
        @(posedge clk); #1;
        @(posedge clk); #1;
        search_val = 8'hAB; #1;
        check(1'b1, 3'd0, "no push: 0xAB still at pos 0");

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
