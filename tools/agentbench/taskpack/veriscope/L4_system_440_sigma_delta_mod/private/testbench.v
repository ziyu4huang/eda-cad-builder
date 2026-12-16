`timescale 1ns/1ps

module tb_sigma_delta_1st;

    reg clk, rst;
    reg [7:0] data_in;
    reg valid_in;
    wire bitstream_out;

    sigma_delta_1st uut (
        .clk(clk), .rst(rst),
        .data_in(data_in),
        .valid_in(valid_in),
        .bitstream_out(bitstream_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer ones_count;
    integer total_cycles;
    integer i;

    task check;
        input exp_out;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (bitstream_out !== exp_out) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %b, exp %b", test_num, desc, bitstream_out, exp_out);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task check_density;
        input integer ones;
        input integer total;
        input integer exp_pct_min;
        input integer exp_pct_max;
        input [255:0] desc;
        integer pct;
        begin
            test_num = test_num + 1;
            pct = (ones * 100) / total;
            if (pct < exp_pct_min || pct > exp_pct_max) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - density=%0d%% exp %0d-%0d%%",
                         test_num, desc, pct, exp_pct_min, exp_pct_max);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing First-Order Sigma-Delta Modulator...");

        rst = 1; data_in = 8'h00; valid_in = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: After reset, output is 0
        check(1'b0, "Reset output 0");

        // Test 2: Step-by-step trace with input = 0
        // Accumulator starts at 0, feedback=0(since output=0), error=0-0=0
        // acc=0+0=0 >=0 => output=1
        data_in = 8'h00;
        valid_in = 1;
        @(posedge clk); #1;
        check(1'b1, "Input 0 cycle 1: acc=0 >=0 so out=1");

        // Now output=1, feedback=255, error=0-255=-255
        // acc=0+(-255)=-255 <0 => output=0
        @(posedge clk); #1;
        check(1'b0, "Input 0 cycle 2: acc=-255 <0 so out=0");

        // Now output=0, feedback=0, error=0-0=0
        // acc=-255+0=-255 <0 => output=0
        @(posedge clk); #1;
        check(1'b0, "Input 0 cycle 3: acc=-255 still <0");

        valid_in = 0;
        @(posedge clk); #1;

        // Test 3: Input 255 (full scale) density test
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        data_in = 8'hFF; // 255
        valid_in = 1;
        ones_count = 0;
        total_cycles = 256;
        for (i = 0; i < total_cycles; i = i + 1) begin
            @(posedge clk); #1;
            if (bitstream_out) ones_count = ones_count + 1;
        end
        valid_in = 0;
        // 255/255 = 100%, but first cycle after reset may be different
        check_density(ones_count, total_cycles, 95, 100, "Input 0xFF density ~100%");

        // Test 4: Input 0 density test
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        data_in = 8'h00;
        valid_in = 1;
        ones_count = 0;
        total_cycles = 256;
        for (i = 0; i < total_cycles; i = i + 1) begin
            @(posedge clk); #1;
            if (bitstream_out) ones_count = ones_count + 1;
        end
        valid_in = 0;
        // 0/255 ~ 0%
        check_density(ones_count, total_cycles, 0, 5, "Input 0x00 density ~0%");

        // Test 5: Input 128 density test (should be ~50%)
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        data_in = 8'h80; // 128
        valid_in = 1;
        ones_count = 0;
        total_cycles = 512;
        for (i = 0; i < total_cycles; i = i + 1) begin
            @(posedge clk); #1;
            if (bitstream_out) ones_count = ones_count + 1;
        end
        valid_in = 0;
        check_density(ones_count, total_cycles, 40, 60, "Input 0x80 density ~50%");

        // Test 6: Input 64 density test (should be ~25%)
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        data_in = 8'h40; // 64
        valid_in = 1;
        ones_count = 0;
        total_cycles = 512;
        for (i = 0; i < total_cycles; i = i + 1) begin
            @(posedge clk); #1;
            if (bitstream_out) ones_count = ones_count + 1;
        end
        valid_in = 0;
        check_density(ones_count, total_cycles, 18, 32, "Input 0x40 density ~25%");

        // Test 7: Input 192 density test (should be ~75%)
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        data_in = 8'hC0; // 192
        valid_in = 1;
        ones_count = 0;
        total_cycles = 512;
        for (i = 0; i < total_cycles; i = i + 1) begin
            @(posedge clk); #1;
            if (bitstream_out) ones_count = ones_count + 1;
        end
        valid_in = 0;
        check_density(ones_count, total_cycles, 68, 82, "Input 0xC0 density ~75%");

        // Test 8: valid_in=0 holds state
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        data_in = 8'hFF;
        valid_in = 1;
        @(posedge clk); #1;
        valid_in = 0;
        // Output should hold
        @(posedge clk); #1;
        @(posedge clk); #1;
        // Still same as after first valid cycle
        check(1'b1, "Hold state when valid=0");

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
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
