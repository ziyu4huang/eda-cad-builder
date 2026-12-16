`timescale 1ns/1ps

module tb_lfsr_prng_16;

    reg clk;
    reg rst;
    reg [15:0] seed;
    reg load_seed;
    wire [15:0] rand_out;

    lfsr_prng_16 uut (
        .clk(clk),
        .rst(rst),
        .seed(seed),
        .load_seed(load_seed),
        .rand_out(rand_out)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    always #5 clk = ~clk;

    task check_val;
        input [15:0] expected;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (rand_out === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got=%h exp=%h", test_num, test_desc, rand_out, expected);
            end
        end
    endtask

    // Reference model
    reg [15:0] ref_lfsr;
    wire ref_fb;
    assign ref_fb = ref_lfsr[15] ^ ref_lfsr[14] ^ ref_lfsr[12] ^ ref_lfsr[3];

    integer i;

    initial begin
        $display("Testing 16-bit LFSR PRNG...");
        clk = 0;
        rst = 0;
        seed = 16'd0;
        load_seed = 0;

        // Test 1: Reset
        rst = 1;
        @(posedge clk); #1;
        check_val(16'hACE1, "reset value");

        // Test 2: Run a few cycles after reset
        rst = 0;
        ref_lfsr = 16'hACE1;

        for (i = 0; i < 20; i = i + 1) begin
            ref_lfsr = {ref_lfsr[14:0], ref_lfsr[15] ^ ref_lfsr[14] ^ ref_lfsr[12] ^ ref_lfsr[3]};
            @(posedge clk); #1;
            check_val(ref_lfsr, "free-run after reset");
        end

        // Test 3: Load a custom seed
        seed = 16'hBEEF;
        load_seed = 1;
        @(posedge clk); #1;
        check_val(16'hBEEF, "load seed BEEF");

        load_seed = 0;
        ref_lfsr = 16'hBEEF;
        for (i = 0; i < 20; i = i + 1) begin
            ref_lfsr = {ref_lfsr[14:0], ref_lfsr[15] ^ ref_lfsr[14] ^ ref_lfsr[12] ^ ref_lfsr[3]};
            @(posedge clk); #1;
            check_val(ref_lfsr, "free-run after seed BEEF");
        end

        // Test 4: Load zero seed (should use default)
        seed = 16'd0;
        load_seed = 1;
        @(posedge clk); #1;
        check_val(16'hACE1, "load zero seed -> default");
        load_seed = 0;

        ref_lfsr = 16'hACE1;
        for (i = 0; i < 10; i = i + 1) begin
            ref_lfsr = {ref_lfsr[14:0], ref_lfsr[15] ^ ref_lfsr[14] ^ ref_lfsr[12] ^ ref_lfsr[3]};
            @(posedge clk); #1;
            check_val(ref_lfsr, "free-run after zero seed");
        end

        // Test 5: Load seed 1 (minimum non-zero)
        seed = 16'h0001;
        load_seed = 1;
        @(posedge clk); #1;
        check_val(16'h0001, "load seed 0001");
        load_seed = 0;

        ref_lfsr = 16'h0001;
        for (i = 0; i < 15; i = i + 1) begin
            ref_lfsr = {ref_lfsr[14:0], ref_lfsr[15] ^ ref_lfsr[14] ^ ref_lfsr[12] ^ ref_lfsr[3]};
            @(posedge clk); #1;
            check_val(ref_lfsr, "free-run after seed 0001");
        end

        // Test 6: Load seed FFFF
        seed = 16'hFFFF;
        load_seed = 1;
        @(posedge clk); #1;
        check_val(16'hFFFF, "load seed FFFF");
        load_seed = 0;

        ref_lfsr = 16'hFFFF;
        for (i = 0; i < 15; i = i + 1) begin
            ref_lfsr = {ref_lfsr[14:0], ref_lfsr[15] ^ ref_lfsr[14] ^ ref_lfsr[12] ^ ref_lfsr[3]};
            @(posedge clk); #1;
            check_val(ref_lfsr, "free-run after seed FFFF");
        end

        // Test 7: Reset during operation
        rst = 1;
        @(posedge clk); #1;
        check_val(16'hACE1, "reset during operation");
        rst = 0;

        // Test 8: Verify sequence does not repeat in short window
        ref_lfsr = 16'hACE1;
        for (i = 0; i < 50; i = i + 1) begin
            ref_lfsr = {ref_lfsr[14:0], ref_lfsr[15] ^ ref_lfsr[14] ^ ref_lfsr[12] ^ ref_lfsr[3]};
            @(posedge clk); #1;
            check_val(ref_lfsr, "long run sequence check");
        end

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
