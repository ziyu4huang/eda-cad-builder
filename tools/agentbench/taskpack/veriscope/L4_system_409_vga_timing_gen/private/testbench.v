`timescale 1ns/1ps

module tb_vga_timing;

    reg clk;
    reg rst;
    wire hsync;
    wire vsync;
    wire display_en;
    wire [9:0] pixel_x;
    wire [9:0] pixel_y;

    vga_timing uut (
        .clk(clk),
        .rst(rst),
        .hsync(hsync),
        .vsync(vsync),
        .display_en(display_en),
        .pixel_x(pixel_x),
        .pixel_y(pixel_y)
    );

    initial clk = 0;
    always #5 clk = ~clk; // fast clock for simulation speed

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer i;

    task check;
        input [9:0] exp_px;
        input [9:0] exp_py;
        input       exp_hs;
        input       exp_vs;
        input       exp_de;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (pixel_x === exp_px && pixel_y === exp_py &&
                hsync === exp_hs && vsync === exp_vs && display_en === exp_de) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  pixel_x=%0d (exp %0d), pixel_y=%0d (exp %0d)",
                         pixel_x, exp_px, pixel_y, exp_py);
                $display("  hsync=%b (exp %b), vsync=%b (exp %b), display_en=%b (exp %b)",
                         hsync, exp_hs, vsync, exp_vs, display_en, exp_de);
            end
        end
    endtask

    // Count h/v edges for structural tests
    integer hsync_fall_count;
    integer vsync_fall_count;
    reg hsync_prev, vsync_prev;

    // Track counters using reference model
    reg [9:0] ref_hcount;
    reg [9:0] ref_vcount;
    integer mismatch_count;

    initial begin
        $display("Testing VGA Timing Generator...");

        rst = 1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check(10'd0, 10'd0, 1'b1, 1'b1, 1'b1, "Reset: counters=0, syncs high, de on");

        rst = 0;

        // Test pixel counting for first few pixels
        @(posedge clk); #1;
        check(10'd1, 10'd0, 1'b1, 1'b1, 1'b1, "Pixel (1,0)");

        @(posedge clk); #1;
        check(10'd2, 10'd0, 1'b1, 1'b1, 1'b1, "Pixel (2,0)");

        // Advance to pixel 639
        for (i = 0; i < 637; i = i + 1) @(posedge clk);
        #1;
        check(10'd639, 10'd0, 1'b1, 1'b1, 1'b1, "Pixel (639,0) last active");

        // Pixel 640: front porch
        @(posedge clk); #1;
        check(10'd640, 10'd0, 1'b1, 1'b1, 1'b0, "Pixel (640,0) FP start");

        // Advance to pixel 655
        for (i = 0; i < 15; i = i + 1) @(posedge clk);
        #1;
        check(10'd655, 10'd0, 1'b1, 1'b1, 1'b0, "Pixel (655,0) FP end");

        // Pixel 656: hsync starts
        @(posedge clk); #1;
        check(10'd656, 10'd0, 1'b0, 1'b1, 1'b0, "Pixel (656,0) HSYNC on");

        // Pixel 751: last hsync
        for (i = 0; i < 95; i = i + 1) @(posedge clk);
        #1;
        check(10'd751, 10'd0, 1'b0, 1'b1, 1'b0, "Pixel (751,0) HSYNC last");

        // Pixel 752: back porch
        @(posedge clk); #1;
        check(10'd752, 10'd0, 1'b1, 1'b1, 1'b0, "Pixel (752,0) BP start");

        // Pixel 799: end of line
        for (i = 0; i < 47; i = i + 1) @(posedge clk);
        #1;
        check(10'd799, 10'd0, 1'b1, 1'b1, 1'b0, "Pixel (799,0) end of line");

        // Line 1
        @(posedge clk); #1;
        check(10'd0, 10'd1, 1'b1, 1'b1, 1'b1, "Pixel (0,1) new line");

        // Now run through a few complete lines using reference model
        // We're at start of line 1 (just checked pixel 0).
        // Run reference model for ~3 full lines and check every transition
        ref_hcount = 10'd0; // current pixel_x is 0
        ref_vcount = 10'd1; // current pixel_y is 1
        mismatch_count = 0;
        for (i = 0; i < 3 * 800 - 1; i = i + 1) begin
            @(posedge clk); #1;
            // advance reference
            if (ref_hcount == 799) begin
                ref_hcount = 0;
                if (ref_vcount == 524)
                    ref_vcount = 0;
                else
                    ref_vcount = ref_vcount + 1;
            end else begin
                ref_hcount = ref_hcount + 1;
            end
            if (pixel_x !== ref_hcount || pixel_y !== ref_vcount) begin
                if (mismatch_count < 5) begin
                    $display("[FAIL] Ref model: px=%0d (exp %0d), py=%0d (exp %0d) at step %0d",
                             pixel_x, ref_hcount, pixel_y, ref_vcount, i);
                end
                mismatch_count = mismatch_count + 1;
            end
        end
        test_num = test_num + 1;
        if (mismatch_count == 0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reference model check had %0d mismatches in 3 lines", test_num, mismatch_count);
        end

        // Now we're at some position in line 4. Let's reset and do vsync test.
        rst = 1;
        @(posedge clk); @(posedge clk); #1;
        rst = 0;

        // Run until we see the first hsync falling edge and count total h_period
        // Wait for hsync to go low
        begin : wait_hsync_low
            integer wt;
            wt = 0;
            while (hsync !== 1'b0 && wt < 900) begin
                @(posedge clk); #1;
                wt = wt + 1;
            end
        end
        // Now count until hsync goes high
        begin : hsync_width_block
            integer hw;
            hw = 0;
            while (hsync === 1'b0) begin
                @(posedge clk); #1;
                hw = hw + 1;
            end
            test_num = test_num + 1;
            if (hw == 96) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: HSYNC width = %0d (exp 96)", test_num, hw);
            end
        end

        // Count full horizontal period (hsync-to-hsync)
        // We just exited hsync (hsync is high now). Wait for next hsync falling edge.
        begin : wait_hsync_low2
            integer wt;
            wt = 0;
            while (hsync !== 1'b0 && wt < 900) begin
                @(posedge clk); #1;
                wt = wt + 1;
            end
        end
        // Now at falling edge of hsync. Count until next falling edge.
        begin : hperiod_block
            integer hp;
            hp = 0;
            // First, wait for hsync to go back high (end of current pulse)
            while (hsync === 1'b0) begin
                @(posedge clk); #1;
                hp = hp + 1;
            end
            // Now hsync is high. Wait for next falling edge.
            while (hsync !== 1'b0) begin
                @(posedge clk); #1;
                hp = hp + 1;
            end
            // hp should now be 800 (one full period)
            test_num = test_num + 1;
            if (hp == 800) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: H period = %0d (exp 800)", test_num, hp);
            end
        end

        // Count vertical period: count hsync pulses until vsync falls, rises, falls again
        // Reset and count lines until vsync
        rst = 1;
        @(posedge clk); @(posedge clk); #1;
        rst = 0;

        // Count lines until vsync goes low
        begin : vsync_test_block
            integer line_count;
            integer vsync_width;
            line_count = 0;
            // Wait for first hsync falling edge
            while (hsync !== 1'b0) begin @(posedge clk); #1; end
            while (hsync !== 1'b1) begin @(posedge clk); #1; end
            // Now we're past the first hsync pulse
            // Count hsync pulses until vsync falls
            while (vsync !== 1'b0) begin
                @(posedge clk); #1;
                if (pixel_x == 10'd656) begin
                    line_count = line_count + 1;
                end
            end
            // vsync went low. Verify vsync width in lines.
            vsync_width = 0;
            while (vsync === 1'b0) begin
                if (pixel_x == 10'd0)
                    vsync_width = vsync_width + 1;
                @(posedge clk); #1;
            end
            test_num = test_num + 1;
            if (vsync_width == 2) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: VSYNC width = %0d lines (exp 2)", test_num, vsync_width);
            end
        end

        // Test display_en: verify it follows pixel_x < 640 && pixel_y < 480
        // Already tested above via check() calls. Add one more structural check:
        // At current position, run 800 clocks and check display_en correctness
        begin : de_test_block
            integer de_errs;
            de_errs = 0;
            for (i = 0; i < 800; i = i + 1) begin
                @(posedge clk); #1;
                if (display_en !== ((pixel_x < 640) && (pixel_y < 480))) begin
                    de_errs = de_errs + 1;
                end
            end
            test_num = test_num + 1;
            if (de_errs == 0) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: display_en errors: %0d in 800 clocks", test_num, de_errs);
            end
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

    // Timeout
    initial begin
        #100000000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
