`timescale 1ns/1ps

module tb_lru_cache_2way;

    reg        clk;
    reg        rst;
    reg  [7:0] addr;
    reg        lookup;
    wire       hit;
    wire [7:0] hit_data;
    reg        write_en;
    reg  [7:0] write_data;

    lru_cache_2way uut (
        .clk(clk),
        .rst(rst),
        .addr(addr),
        .lookup(lookup),
        .hit(hit),
        .hit_data(hit_data),
        .write_en(write_en),
        .write_data(write_data)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_hit;
        input exp_hit;
        input [7:0] exp_data;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (hit === exp_hit && (exp_hit == 0 || hit_data === exp_data)) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - hit=%b (exp %b), hit_data=0x%02h (exp 0x%02h)",
                         test_num, test_desc, hit, exp_hit, hit_data, exp_data);
            end
        end
    endtask

    task cache_write;
        input [7:0] a;
        input [7:0] d;
        begin
            @(posedge clk);
            #1;
            addr = a;
            write_data = d;
            write_en = 1;
            lookup = 0;
            @(posedge clk);
            #1;
            write_en = 0;
        end
    endtask

    task cache_lookup;
        input [7:0] a;
        begin
            @(posedge clk);
            #1;
            addr = a;
            lookup = 1;
            write_en = 0;
            @(posedge clk);
            #1;
            lookup = 0;
        end
    endtask

    initial begin
        $display("Testing 2-Way Set-Associative LRU Cache...");

        // Initialize
        rst = 1; lookup = 0; write_en = 0; addr = 0; write_data = 0;
        @(posedge clk); @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;

        // Test 1: Miss on empty cache
        // addr=0x04 -> tag=1, set=0
        cache_lookup(8'h04);
        check_hit(1'b0, 8'h00, "Miss on empty cache");

        // Test 2: Write then lookup hit
        // addr=0x04 (tag=1, set=0), data=0xAA
        cache_write(8'h04, 8'hAA);
        cache_lookup(8'h04);
        check_hit(1'b1, 8'hAA, "Hit after write: tag=1,set=0");

        // Test 3: Miss on different tag, same set
        // addr=0x08 -> tag=2, set=0
        cache_lookup(8'h08);
        check_hit(1'b0, 8'h00, "Miss: tag=2,set=0 (not written yet)");

        // Test 4: Write second way in same set
        // addr=0x08 (tag=2, set=0), data=0xBB
        cache_write(8'h08, 8'hBB);
        cache_lookup(8'h08);
        check_hit(1'b1, 8'hBB, "Hit after write: tag=2,set=0 way1");

        // Test 5: First entry still there
        cache_lookup(8'h04);
        check_hit(1'b1, 8'hAA, "Hit: tag=1,set=0 still present");

        // Test 6: Third tag in same set evicts LRU
        // After test 5, way 0 (tag=1) was accessed last, so way 1 (tag=2) is LRU
        // Write addr=0x0C (tag=3, set=0), data=0xCC -> evicts tag=2 (way 1, LRU)
        cache_write(8'h0C, 8'hCC);
        cache_lookup(8'h0C);
        check_hit(1'b1, 8'hCC, "Hit: tag=3,set=0 after LRU eviction");

        // Test 7: Evicted entry should miss
        cache_lookup(8'h08);
        check_hit(1'b0, 8'h00, "Miss: tag=2,set=0 was evicted (LRU)");

        // Test 8: Non-evicted entry still present
        cache_lookup(8'h04);
        check_hit(1'b1, 8'hAA, "Hit: tag=1,set=0 survived eviction");

        // Test 9: Different set should be independent
        // addr=0x05 -> tag=1, set=1
        cache_write(8'h05, 8'hDD);
        cache_lookup(8'h05);
        check_hit(1'b1, 8'hDD, "Hit: tag=1,set=1 (different set)");

        // Test 10: Set 0 unaffected
        cache_lookup(8'h04);
        check_hit(1'b1, 8'hAA, "Hit: set 0 unaffected by set 1 write");

        // Test 11: Update existing entry data
        cache_write(8'h04, 8'hEE);
        cache_lookup(8'h04);
        check_hit(1'b1, 8'hEE, "Hit: updated data 0xEE at tag=1,set=0");

        // Test 12: Write to all 4 sets
        cache_write(8'h06, 8'h11);  // tag=1, set=2
        cache_write(8'h07, 8'h22);  // tag=1, set=3
        cache_lookup(8'h06);
        check_hit(1'b1, 8'h11, "Hit: tag=1,set=2");

        // Test 13: Lookup set 3
        cache_lookup(8'h07);
        check_hit(1'b1, 8'h22, "Hit: tag=1,set=3");

        // Test 14: Fill both ways of set 2
        cache_write(8'h0A, 8'h33);  // tag=2, set=2
        cache_lookup(8'h06);
        check_hit(1'b1, 8'h11, "Hit: tag=1,set=2 still there");

        // Test 15: Lookup second way of set 2
        cache_lookup(8'h0A);
        check_hit(1'b1, 8'h33, "Hit: tag=2,set=2");

        // Test 16: LRU replacement test
        // Set 2 has: way0=tag1(0x11), way1=tag2(0x33)
        // Last accessed was tag=2 (way1), so tag=1 (way0) is LRU
        // Write tag=3 to set 2 -> should evict way0 (tag=1)
        cache_write(8'h0E, 8'h44);  // tag=3, set=2
        cache_lookup(8'h0E);
        check_hit(1'b1, 8'h44, "Hit: tag=3,set=2 after LRU eviction");

        // Test 17: Evicted tag=1 in set 2 should miss
        cache_lookup(8'h06);
        check_hit(1'b0, 8'h00, "Miss: tag=1,set=2 was evicted (LRU)");

        // Test 18: tag=2 should still be there
        cache_lookup(8'h0A);
        check_hit(1'b1, 8'h33, "Hit: tag=2,set=2 survived");

        // Test 19: Reset clears everything
        @(posedge clk);
        #1;
        rst = 1;
        @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;

        cache_lookup(8'h04);
        check_hit(1'b0, 8'h00, "Miss after reset: tag=1,set=0");

        // Test 20: Cache works after reset
        cache_write(8'h04, 8'hFF);
        cache_lookup(8'h04);
        check_hit(1'b1, 8'hFF, "Hit after reset: write and read back 0xFF");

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
