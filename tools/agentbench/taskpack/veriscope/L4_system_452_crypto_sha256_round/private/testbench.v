`timescale 1ns/1ps

module tb_sha256_round;

    reg  [31:0] a_in, b_in, c_in, d_in;
    reg  [31:0] e_in, f_in, g_in, h_in;
    reg  [31:0] w, k;
    wire [31:0] a_out, b_out, c_out, d_out;
    wire [31:0] e_out, f_out, g_out, h_out;

    sha256_round uut (
        .a_in(a_in), .b_in(b_in), .c_in(c_in), .d_in(d_in),
        .e_in(e_in), .f_in(f_in), .g_in(g_in), .h_in(h_in),
        .w(w), .k(k),
        .a_out(a_out), .b_out(b_out), .c_out(c_out), .d_out(d_out),
        .e_out(e_out), .f_out(f_out), .g_out(g_out), .h_out(h_out)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Helper function for right rotation in testbench
    function [31:0] rotr;
        input [31:0] x;
        input integer n;
        begin
            rotr = (x >> n) | (x << (32 - n));
        end
    endfunction

    // Expected computation
    reg [31:0] exp_a, exp_b, exp_c, exp_d;
    reg [31:0] exp_e, exp_f, exp_g, exp_h;
    reg [31:0] sigma1, ch, temp1, sigma0, maj, temp2;

    task compute_expected;
        begin
            sigma1 = rotr(e_in, 6) ^ rotr(e_in, 11) ^ rotr(e_in, 25);
            ch = (e_in & f_in) ^ (~e_in & g_in);
            temp1 = h_in + sigma1 + ch + k + w;
            sigma0 = rotr(a_in, 2) ^ rotr(a_in, 13) ^ rotr(a_in, 22);
            maj = (a_in & b_in) ^ (a_in & c_in) ^ (b_in & c_in);
            temp2 = sigma0 + maj;
            exp_h = g_in;
            exp_g = f_in;
            exp_f = e_in;
            exp_e = d_in + temp1;
            exp_d = c_in;
            exp_c = b_in;
            exp_b = a_in;
            exp_a = temp1 + temp2;
        end
    endtask

    task check_result;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            compute_expected;
            #1;
            if (a_out === exp_a && b_out === exp_b && c_out === exp_c && d_out === exp_d &&
                e_out === exp_e && f_out === exp_f && g_out === exp_g && h_out === exp_h) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                if (a_out !== exp_a) $display("  a_out: got %h exp %h", a_out, exp_a);
                if (b_out !== exp_b) $display("  b_out: got %h exp %h", b_out, exp_b);
                if (c_out !== exp_c) $display("  c_out: got %h exp %h", c_out, exp_c);
                if (d_out !== exp_d) $display("  d_out: got %h exp %h", d_out, exp_d);
                if (e_out !== exp_e) $display("  e_out: got %h exp %h", e_out, exp_e);
                if (f_out !== exp_f) $display("  f_out: got %h exp %h", f_out, exp_f);
                if (g_out !== exp_g) $display("  g_out: got %h exp %h", g_out, exp_g);
                if (h_out !== exp_h) $display("  h_out: got %h exp %h", h_out, exp_h);
            end
        end
    endtask

    initial begin
        $display("Testing SHA-256 Compression Round...");

        // Test 1: All zeros
        a_in = 32'h0; b_in = 32'h0; c_in = 32'h0; d_in = 32'h0;
        e_in = 32'h0; f_in = 32'h0; g_in = 32'h0; h_in = 32'h0;
        w = 32'h0; k = 32'h0;
        check_result("All zeros");

        // Test 2: SHA-256 initial hash values, round 0
        // H0 initial values from FIPS 180-4
        a_in = 32'h6a09e667; b_in = 32'hbb67ae85;
        c_in = 32'h3c6ef372; d_in = 32'ha54ff53a;
        e_in = 32'h510e527f; f_in = 32'h9b05688c;
        g_in = 32'h1f83d9ab; h_in = 32'h5be0cd19;
        w = 32'h61626380; // "abc" padded, first word
        k = 32'h428a2f98; // K[0]
        check_result("SHA-256 round 0 with abc message");

        // Test 3: All ones
        a_in = 32'hFFFFFFFF; b_in = 32'hFFFFFFFF;
        c_in = 32'hFFFFFFFF; d_in = 32'hFFFFFFFF;
        e_in = 32'hFFFFFFFF; f_in = 32'hFFFFFFFF;
        g_in = 32'hFFFFFFFF; h_in = 32'hFFFFFFFF;
        w = 32'hFFFFFFFF; k = 32'hFFFFFFFF;
        check_result("All ones");

        // Test 4: Verify b_out = a_in passthrough
        a_in = 32'hDEADBEEF; b_in = 32'h0; c_in = 32'h0; d_in = 32'h0;
        e_in = 32'h0; f_in = 32'h0; g_in = 32'h0; h_in = 32'h0;
        w = 32'h0; k = 32'h0;
        #1;
        test_num = test_num + 1;
        if (b_out === 32'hDEADBEEF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: b_out should equal a_in (DEADBEEF), got %h", test_num, b_out);
        end

        // Test 5: Verify h_out = g_in passthrough
        a_in = 32'h0; b_in = 32'h0; c_in = 32'h0; d_in = 32'h0;
        e_in = 32'h0; f_in = 32'h0; g_in = 32'hCAFEBABE; h_in = 32'h0;
        w = 32'h0; k = 32'h0;
        #1;
        test_num = test_num + 1;
        if (h_out === 32'hCAFEBABE) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: h_out should equal g_in (CAFEBABE), got %h", test_num, h_out);
        end

        // Test 6: Various specific values
        a_in = 32'h12345678; b_in = 32'h9ABCDEF0;
        c_in = 32'h0F0F0F0F; d_in = 32'hF0F0F0F0;
        e_in = 32'hAAAAAAAA; f_in = 32'h55555555;
        g_in = 32'h01020304; h_in = 32'h05060708;
        w = 32'h11223344; k = 32'h55667788;
        check_result("Mixed values");

        // Test 7: Round constant K[1] with different message
        a_in = 32'h6a09e667; b_in = 32'hbb67ae85;
        c_in = 32'h3c6ef372; d_in = 32'ha54ff53a;
        e_in = 32'h510e527f; f_in = 32'h9b05688c;
        g_in = 32'h1f83d9ab; h_in = 32'h5be0cd19;
        w = 32'h00000000;
        k = 32'h71374491; // K[1]
        check_result("SHA-256 K[1] with w=0");

        // Test 8: Ch function verification
        // When e=FFFFFFFF, Ch = (FFFFFFFF & f) ^ (00000000 & g) = f
        a_in = 32'h0; b_in = 32'h0; c_in = 32'h0; d_in = 32'h0;
        e_in = 32'hFFFFFFFF; f_in = 32'h12345678; g_in = 32'h9ABCDEF0; h_in = 32'h0;
        w = 32'h0; k = 32'h0;
        check_result("Ch with e=all-ones");

        // Test 9: Maj function verification
        // When a=b=c=FFFFFFFF, Maj = FFFFFFFF
        a_in = 32'hFFFFFFFF; b_in = 32'hFFFFFFFF; c_in = 32'hFFFFFFFF; d_in = 32'h0;
        e_in = 32'h0; f_in = 32'h0; g_in = 32'h0; h_in = 32'h0;
        w = 32'h0; k = 32'h0;
        check_result("Maj with a=b=c=all-ones");

        // Test 10: Single bit patterns
        a_in = 32'h80000000; b_in = 32'h40000000;
        c_in = 32'h20000000; d_in = 32'h10000000;
        e_in = 32'h08000000; f_in = 32'h04000000;
        g_in = 32'h02000000; h_in = 32'h01000000;
        w = 32'h00800000; k = 32'h00400000;
        check_result("Single bit patterns");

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
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
