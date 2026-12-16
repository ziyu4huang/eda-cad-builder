`timescale 1ns/1ps

module tb_cam_4x8;

    reg        clk;
    reg        rst;
    reg        write_en;
    reg  [1:0] write_addr;
    reg  [7:0] write_data;
    reg  [7:0] search_data;
    wire       match;
    wire [1:0] match_addr;

    cam_4x8 uut (
        .clk(clk),
        .rst(rst),
        .write_en(write_en),
        .write_addr(write_addr),
        .write_data(write_data),
        .search_data(search_data),
        .match(match),
        .match_addr(match_addr)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_search;
        input exp_match;
        input [1:0] exp_addr;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (match === exp_match && (exp_match == 0 || match_addr === exp_addr)) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - match=%b (exp %b), match_addr=%0d (exp %0d), search=0x%02h",
                         test_num, test_desc, match, exp_match, match_addr, exp_addr, search_data);
            end
        end
    endtask

    task write_entry;
        input [1:0] addr;
        input [7:0] data;
        begin
            @(posedge clk);
            #1;
            write_en = 1;
            write_addr = addr;
            write_data = data;
            @(posedge clk);
            #1;
            write_en = 0;
        end
    endtask

    initial begin
        $display("Testing 4-Entry 8-bit Content Addressable Memory...");

        // Initialize
        rst = 1; write_en = 0; write_addr = 0; write_data = 0; search_data = 0;
        @(posedge clk); @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;

        // Test 1: No match after reset (all invalid)
        search_data = 8'h00;
        #5;
        check_search(1'b0, 2'd0, "No match after reset (all invalid)");

        // Test 2: Write 0xAA to addr 0, search for it
        write_entry(2'd0, 8'hAA);
        search_data = 8'hAA;
        #5;
        check_search(1'b1, 2'd0, "Match 0xAA at addr 0");

        // Test 3: Search for non-existent value
        search_data = 8'hBB;
        #5;
        check_search(1'b0, 2'd0, "No match for 0xBB");

        // Test 4: Write 0xBB to addr 1, search for it
        write_entry(2'd1, 8'hBB);
        search_data = 8'hBB;
        #5;
        check_search(1'b1, 2'd1, "Match 0xBB at addr 1");

        // Test 5: Still can find 0xAA at addr 0
        search_data = 8'hAA;
        #5;
        check_search(1'b1, 2'd0, "Still match 0xAA at addr 0");

        // Test 6: Write 0xCC to addr 2, 0xDD to addr 3
        write_entry(2'd2, 8'hCC);
        write_entry(2'd3, 8'hDD);

        search_data = 8'hCC;
        #5;
        check_search(1'b1, 2'd2, "Match 0xCC at addr 2");

        // Test 7: Search for 0xDD
        search_data = 8'hDD;
        #5;
        check_search(1'b1, 2'd3, "Match 0xDD at addr 3");

        // Test 8: Search for non-existent 0xEE
        search_data = 8'hEE;
        #5;
        check_search(1'b0, 2'd0, "No match for 0xEE");

        // Test 9: Priority test - write same value to multiple entries
        // Write 0xFF to addr 0 and addr 2
        write_entry(2'd0, 8'hFF);
        write_entry(2'd2, 8'hFF);
        search_data = 8'hFF;
        #5;
        check_search(1'b1, 2'd0, "Priority: 0xFF at addr 0 (lowest wins)");

        // Test 10: Write 0xFF also to addr 3
        write_entry(2'd3, 8'hFF);
        search_data = 8'hFF;
        #5;
        check_search(1'b1, 2'd0, "Priority: still addr 0 with 3 matches");

        // Test 11: Overwrite addr 0 with different value
        write_entry(2'd0, 8'h11);
        search_data = 8'hFF;
        #5;
        check_search(1'b1, 2'd2, "After overwrite addr 0: 0xFF at addr 2");

        // Test 12: Search for the overwritten value
        search_data = 8'h11;
        #5;
        check_search(1'b1, 2'd0, "Match overwritten 0x11 at addr 0");

        // Test 13: Reset and verify all invalid
        @(posedge clk);
        #1;
        rst = 1;
        @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;

        search_data = 8'hFF;
        #5;
        check_search(1'b0, 2'd0, "No match after reset");

        search_data = 8'h11;
        #5;
        check_search(1'b0, 2'd0, "No match for 0x11 after reset");

        // Test 15: Re-populate after reset
        write_entry(2'd3, 8'h99);
        search_data = 8'h99;
        #5;
        check_search(1'b1, 2'd3, "Match 0x99 at addr 3 after reset");

        // Test 16: Write and search 0x00
        write_entry(2'd1, 8'h00);
        search_data = 8'h00;
        #5;
        check_search(1'b1, 2'd1, "Match 0x00 at addr 1");

        // Test 17: All same value, priority
        write_entry(2'd0, 8'h42);
        write_entry(2'd1, 8'h42);
        write_entry(2'd2, 8'h42);
        write_entry(2'd3, 8'h42);
        search_data = 8'h42;
        #5;
        check_search(1'b1, 2'd0, "All 0x42: lowest addr 0 wins");

        // Test 18: Change addr 0, priority shifts to addr 1
        write_entry(2'd0, 8'h43);
        search_data = 8'h42;
        #5;
        check_search(1'b1, 2'd1, "After changing addr 0: addr 1 wins");

        // Test 19: Change addr 1, priority shifts to addr 2
        write_entry(2'd1, 8'h44);
        search_data = 8'h42;
        #5;
        check_search(1'b1, 2'd2, "After changing addr 1: addr 2 wins");

        // Test 20: Boundary value 0xFF
        write_entry(2'd0, 8'hFF);
        search_data = 8'hFF;
        #5;
        check_search(1'b1, 2'd0, "Boundary 0xFF match");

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

    // Timeout
    initial begin
        #50000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
