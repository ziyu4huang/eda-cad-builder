`timescale 1ns/1ps

module tb_tag_mem_4way;

    reg clk, rst;
    reg [11:0] addr;
    reg lookup, write;
    reg [7:0] write_data;
    wire hit;
    wire [7:0] hit_data;
    wire evict;
    wire [7:0] evict_data;

    tag_mem_4way uut (
        .clk(clk), .rst(rst),
        .addr(addr), .lookup(lookup), .write(write),
        .write_data(write_data),
        .hit(hit), .hit_data(hit_data),
        .evict(evict), .evict_data(evict_data)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input exp_hit;
        input [7:0] exp_hit_data;
        input exp_evict;
        input [7:0] exp_evict_data;
        input check_hit_data;
        input check_evict_data;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (hit !== exp_hit ||
                (check_hit_data && hit_data !== exp_hit_data) ||
                evict !== exp_evict ||
                (check_evict_data && evict_data !== exp_evict_data)) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  hit=%b(exp %b) hit_data=%h(exp %h) evict=%b(exp %b) evict_data=%h(exp %h)",
                         hit, exp_hit, hit_data, exp_hit_data, evict, exp_evict, evict_data, exp_evict_data);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    // Helper: build address from tag, set, offset
    function [11:0] make_addr;
        input [7:0] tag;
        input [2:0] set;
        input       offset;
        begin
            make_addr = {tag, set, offset};
        end
    endfunction

    initial begin
        $display("Testing 4-Way Set-Associative Tag Memory with LRU...");

        rst = 1; addr = 0; lookup = 0; write = 0; write_data = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;

        // Test 1: Lookup on empty cache - miss
        addr = make_addr(8'hAA, 3'd0, 1'b0);
        lookup = 1; write = 0;
        @(posedge clk); #1;
        lookup = 0;
        check(1'b0, 8'h00, 1'b0, 8'h00, 1'b0, 1'b0, "Lookup empty cache - miss");

        // Test 2: Write tag AA to set 0 with data 0x11
        addr = make_addr(8'hAA, 3'd0, 1'b0);
        write = 1; write_data = 8'h11;
        @(posedge clk); #1;
        write = 0;
        check(1'b0, 8'h00, 1'b0, 8'h00, 1'b0, 1'b0, "Write AA to set 0 - miss, no evict");

        // Test 3: Lookup tag AA in set 0 - should hit
        addr = make_addr(8'hAA, 3'd0, 1'b0);
        lookup = 1;
        @(posedge clk); #1;
        lookup = 0;
        check(1'b1, 8'h11, 1'b0, 8'h00, 1'b1, 1'b0, "Lookup AA in set 0 - hit");

        // Test 4: Write tag BB to set 0 with data 0x22
        addr = make_addr(8'hBB, 3'd0, 1'b0);
        write = 1; write_data = 8'h22;
        @(posedge clk); #1;
        write = 0;
        check(1'b0, 8'h00, 1'b0, 8'h00, 1'b0, 1'b0, "Write BB to set 0 - no evict");

        // Test 5: Write tag CC to set 0 with data 0x33
        addr = make_addr(8'hCC, 3'd0, 1'b0);
        write = 1; write_data = 8'h33;
        @(posedge clk); #1;
        write = 0;
        check(1'b0, 8'h00, 1'b0, 8'h00, 1'b0, 1'b0, "Write CC to set 0 - no evict");

        // Test 6: Write tag DD to set 0 with data 0x44 (fills all 4 ways)
        addr = make_addr(8'hDD, 3'd0, 1'b0);
        write = 1; write_data = 8'h44;
        @(posedge clk); #1;
        write = 0;
        check(1'b0, 8'h00, 1'b0, 8'h00, 1'b0, 1'b0, "Write DD to set 0 - fills way 3");

        // Test 7: Lookup all 4 tags - should all hit
        addr = make_addr(8'hAA, 3'd0, 1'b0);
        lookup = 1;
        @(posedge clk); #1;
        check(1'b1, 8'h11, 1'b0, 8'h00, 1'b1, 1'b0, "Lookup AA - hit");

        addr = make_addr(8'hBB, 3'd0, 1'b0);
        @(posedge clk); #1;
        check(1'b1, 8'h22, 1'b0, 8'h00, 1'b1, 1'b0, "Lookup BB - hit");

        addr = make_addr(8'hCC, 3'd0, 1'b0);
        @(posedge clk); #1;
        check(1'b1, 8'h33, 1'b0, 8'h00, 1'b1, 1'b0, "Lookup CC - hit");

        addr = make_addr(8'hDD, 3'd0, 1'b0);
        @(posedge clk); #1;
        lookup = 0;
        check(1'b1, 8'h44, 1'b0, 8'h00, 1'b1, 1'b0, "Lookup DD - hit");

        // Test 11: Write 5th tag EE to set 0 - should evict LRU
        // After lookups above: AA(age3), BB(age was decremented), CC, DD(age3 last accessed)
        // LRU ordering: lookups were AA, BB, CC, DD
        // After lookup AA: AA=3, BB dec, CC dec, DD dec
        // After lookup BB: BB=3, AA dec (was 3->2? depends on algo)
        // The exact LRU victim depends on the counter algorithm.
        // With our algorithm: after accessing AA,BB,CC,DD in sequence, the order is:
        // AA is oldest among the 4 lookups done in sequence
        // Actually let's trace the ages carefully.
        // After filling: way0=AA(age?), way1=BB, way2=CC, way3=DD
        // Fill order: AA first (way0,age=3), then BB (way1, age=3, AA decremented to 2)
        //   then CC (way2, age=3, AA->1, BB->2), then DD (way3, age=3, AA->0, BB->1, CC->2)
        // After fill: AA=0, BB=1, CC=2, DD=3
        // Lookup AA: AA old_age=0, set AA=3. Others with age>0 decrement: BB=0, CC=1, DD=2
        // Lookup BB: BB old_age=0, set BB=3. Others with age>0 decrement: AA=2, CC=0, DD=1
        // Lookup CC: CC old_age=0, set CC=3. Others with age>0 decrement: AA=1, BB=2, DD=0
        // Lookup DD: DD old_age=0, set DD=3. Others with age>0 decrement: AA=0, BB=1, CC=2
        // So LRU is AA (age 0)
        addr = make_addr(8'hEE, 3'd0, 1'b0);
        write = 1; write_data = 8'h55;
        @(posedge clk); #1;
        write = 0;
        check(1'b0, 8'h00, 1'b1, 8'h11, 1'b0, 1'b1, "Write EE - evicts AA(0x11)");

        // Test 12: Lookup AA - should miss now
        addr = make_addr(8'hAA, 3'd0, 1'b0);
        lookup = 1;
        @(posedge clk); #1;
        lookup = 0;
        check(1'b0, 8'h00, 1'b0, 8'h00, 1'b0, 1'b0, "Lookup AA after evict - miss");

        // Test 13: Lookup EE - should hit
        addr = make_addr(8'hEE, 3'd0, 1'b0);
        lookup = 1;
        @(posedge clk); #1;
        lookup = 0;
        check(1'b1, 8'h55, 1'b0, 8'h00, 1'b1, 1'b0, "Lookup EE - hit");

        // Test 14: Write to existing tag (update)
        addr = make_addr(8'hBB, 3'd0, 1'b0);
        write = 1; write_data = 8'hFF;
        @(posedge clk); #1;
        write = 0;
        check(1'b1, 8'hFF, 1'b0, 8'h00, 1'b1, 1'b0, "Update BB data to 0xFF");

        // Test 15: Verify update
        addr = make_addr(8'hBB, 3'd0, 1'b0);
        lookup = 1;
        @(posedge clk); #1;
        lookup = 0;
        check(1'b1, 8'hFF, 1'b0, 8'h00, 1'b1, 1'b0, "Verify BB updated to 0xFF");

        // Test 16: Different set (set 1)
        addr = make_addr(8'h10, 3'd1, 1'b0);
        write = 1; write_data = 8'hAB;
        @(posedge clk); #1;
        write = 0;
        check(1'b0, 8'h00, 1'b0, 8'h00, 1'b0, 1'b0, "Write to set 1");

        // Test 17: Lookup set 1
        addr = make_addr(8'h10, 3'd1, 1'b0);
        lookup = 1;
        @(posedge clk); #1;
        lookup = 0;
        check(1'b1, 8'hAB, 1'b0, 8'h00, 1'b1, 1'b0, "Lookup set 1 - hit");

        // Test 18: Reset clears everything
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        addr = make_addr(8'hBB, 3'd0, 1'b0);
        lookup = 1;
        @(posedge clk); #1;
        lookup = 0;
        check(1'b0, 8'h00, 1'b0, 8'h00, 1'b0, 1'b0, "After reset, BB is gone");

        @(posedge clk); #1;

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

    initial begin
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
