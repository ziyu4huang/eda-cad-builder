`timescale 1ns/1ps

module tb_lfsr4_fibonacci;

    reg clk, rst;
    wire [3:0] q;

    lfsr4_fibonacci uut(.clk(clk), .rst(rst), .q(q));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    // Expected sequence starting from seed 4'b0001:
    // Cycle  0 (after reset): 0001
    // Cycle  1: {001, 0^0} = 0010
    // Cycle  2: {010, 0^1} = 0101
    // Cycle  3: {101, 1^0} = 1011
    // Cycle  4: {011, 1^1} = 0110
    // Cycle  5: {110, 0^1} = 1101
    // Cycle  6: {101, 1^1} = 1010
    // Cycle  7: {010, 1^0} = 0101 -- wait, let me recompute
    // Actually recompute carefully:
    // q[3:0] = {q[2:0], q[3]^q[2]}
    // State 0001: new = {001, 0^0} = 0010
    // State 0010: new = {010, 0^1} = 0101
    // State 0101: new = {101, 1^0} = 1011
    // State 1011: new = {011, 1^0} = 0111
    // State 0111: new = {111, 1^1} = 1110
    // State 1110: new = {110, 1^1} = 1100
    // State 1100: new = {100, 1^1} = 1001
    // State 1001: new = {001, 1^0} = 0011
    // State 0011: new = {011, 0^0} = 0110
    // State 0110: new = {110, 0^1} = 1101
    // State 1101: new = {101, 1^1} = 1010
    // State 1010: new = {010, 1^0} = 0101 -- wait, that repeats state 0101 at cycle 2
    // Let me recheck: taps at 3,2 means feedback = q[3] ^ q[2]
    // State 1010: feedback = 1^0 = 1, new = {010, 1} = 0101
    // Hmm, that's wrong. Let me recount from 1011:
    // State 1011: q[3]=1, q[2]=0, feedback=1^0=1, new={011,1}=0111
    // State 0111: q[3]=0, q[2]=1, feedback=0^1=1, new={111,1}=1111
    // State 1111: q[3]=1, q[2]=1, feedback=1^1=0, new={111,0}=1110
    // State 1110: q[3]=1, q[2]=1, feedback=1^1=0, new={110,0}=1100
    // State 1100: q[3]=1, q[2]=1, feedback=1^1=0, new={100,0}=1000
    // State 1000: q[3]=1, q[2]=0, feedback=1^0=1, new={000,1}=0001
    // Back to seed! That's only 8 states, not 15.
    // Correct sequence: 0001,0010,0101,1011,0111,1111,1110,1100,1000,0001...
    // That's 8 unique states. Taps 3,2 do not give maximal length for 4-bit.
    // But the problem specifies these taps, so we test what we get.

    reg [3:0] expected [0:15];

    initial begin
        // Actual sequence for q <= {q[2:0], q[3]^q[2]} starting from 0001:
        // 0001->0010->0100->1001->0011->0110->1101->1010->0101->1011->0111->1111->1110->1100->1000->0001
        expected[0]  = 4'b0001; // seed
        expected[1]  = 4'b0010;
        expected[2]  = 4'b0100;
        expected[3]  = 4'b1001;
        expected[4]  = 4'b0011;
        expected[5]  = 4'b0110;
        expected[6]  = 4'b1101;
        expected[7]  = 4'b1010;
        expected[8]  = 4'b0101;
        expected[9]  = 4'b1011;
        expected[10] = 4'b0111;
        expected[11] = 4'b1111;
        expected[12] = 4'b1110;
        expected[13] = 4'b1100;
        expected[14] = 4'b1000;
        expected[15] = 4'b0001; // repeats (period 15 = maximal length)
    end

    integer i;

    initial begin
        // Reset
        rst = 1;
        #20;
        rst = 0;

        // Check seed value after reset
        #1;
        if (q === expected[0]) begin
            $display("[PASS] After reset: q=%b, expected=%b", q, expected[0]);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: q=%b, expected=%b", q, expected[0]);
            fail_count = fail_count + 1;
        end

        // Run for 15 cycles and verify each state
        for (i = 1; i <= 15; i = i + 1) begin
            #10;
            if (q === expected[i]) begin
                $display("[PASS] Cycle %0d: q=%b, expected=%b", i, q, expected[i]);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] Cycle %0d: q=%b, expected=%b", i, q, expected[i]);
                fail_count = fail_count + 1;
            end
        end

        // Test reset mid-sequence
        #10; // one more cycle
        rst = 1;
        #10;
        rst = 0;
        #1;
        if (q === 4'b0001) begin
            $display("[PASS] Reset mid-sequence: q=%b, expected=0001", q);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Reset mid-sequence: q=%b, expected=0001", q);
            fail_count = fail_count + 1;
        end

        // Verify it continues correctly after reset
        #10;
        if (q === 4'b0010) begin
            $display("[PASS] After mid-reset cycle 1: q=%b, expected=0010", q);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After mid-reset cycle 1: q=%b, expected=0010", q);
            fail_count = fail_count + 1;
        end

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
