`timescale 1ns/1ps

module tb_fir_8tap;

    reg clk;
    reg rst;
    reg signed [7:0] data_in;
    reg data_valid;
    reg signed [7:0] coeff_in;
    reg [2:0] coeff_addr;
    reg coeff_we;
    wire signed [18:0] data_out;
    wire out_valid;

    fir_8tap uut (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .data_valid(data_valid),
        .coeff_in(coeff_in),
        .coeff_addr(coeff_addr),
        .coeff_we(coeff_we),
        .data_out(data_out),
        .out_valid(out_valid)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer i;

    task check;
        input signed [18:0] exp_data;
        input exp_valid;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (data_out === exp_data && out_valid === exp_valid) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  data_out=%0d (exp %0d), out_valid=%b (exp %b)",
                         data_out, exp_data, out_valid, exp_valid);
            end
        end
    endtask

    task load_coeff;
        input [2:0] addr;
        input signed [7:0] val;
        begin
            coeff_addr = addr;
            coeff_in = val;
            coeff_we = 1;
            @(posedge clk); #1;
            coeff_we = 0;
        end
    endtask

    task push_sample;
        input signed [7:0] val;
        begin
            data_in = val;
            data_valid = 1;
            @(posedge clk); #1;
            data_valid = 0;
        end
    endtask

    initial begin
        $display("Testing 8-tap FIR Filter...");

        // Reset
        rst = 1; data_in = 0; data_valid = 0;
        coeff_in = 0; coeff_addr = 0; coeff_we = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check(19'sd0, 1'b0, "Reset state");
        rst = 0;
        @(posedge clk); #1;

        // Load coefficients: simple unity at tap 0 (pass-through)
        // coeff[0]=1, rest=0
        load_coeff(3'd0, 8'sd1);
        for (i = 1; i < 8; i = i + 1) begin
            load_coeff(i[2:0], 8'sd0);
        end

        // Push sample 10 -> output should be 1*10 = 10
        push_sample(8'sd10);
        check(19'sd10, 1'b1, "Unity: in=10 out=10");

        // Push sample 20 -> output should be 1*20 = 20
        push_sample(8'sd20);
        check(19'sd20, 1'b1, "Unity: in=20 out=20");

        // No valid -> out_valid=0
        @(posedge clk); #1;
        check(19'sd20, 1'b0, "No valid, out_valid=0");

        // Load all-ones coefficients (each = 1)
        for (i = 0; i < 8; i = i + 1) begin
            load_coeff(i[2:0], 8'sd1);
        end

        // Reset delay line
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Reload all-ones coefficients (reset cleared them)
        for (i = 0; i < 8; i = i + 1) begin
            load_coeff(i[2:0], 8'sd1);
        end

        // Push x[0]=5: y = 1*5 + 0+0+0+0+0+0+0 = 5
        push_sample(8'sd5);
        check(19'sd5, 1'b1, "AllOnes: x0=5, y=5");

        // Push x[1]=3: y = 1*3 + 1*5 + 0+... = 8
        push_sample(8'sd3);
        check(19'sd8, 1'b1, "AllOnes: x1=3, y=8");

        // Push x[2]=1: y = 1*1 + 1*3 + 1*5 = 9
        push_sample(8'sd1);
        check(19'sd9, 1'b1, "AllOnes: x2=1, y=9");

        // Push x[3]=0: y = 0 + 1 + 3 + 5 = 9
        push_sample(8'sd0);
        check(19'sd9, 1'b1, "AllOnes: x3=0, y=9");

        // Reset and test with signed coefficients
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Load coefficients: [2, -1, 3, 0, 0, 0, 0, 0]
        load_coeff(3'd0, 8'sd2);
        load_coeff(3'd1, -8'sd1);
        load_coeff(3'd2, 8'sd3);
        for (i = 3; i < 8; i = i + 1) begin
            load_coeff(i[2:0], 8'sd0);
        end

        // Push x[0]=10: y = 2*10 = 20
        push_sample(8'sd10);
        check(19'sd20, 1'b1, "Signed: x0=10, y=20");

        // Push x[1]=5: y = 2*5 + (-1)*10 = 10-10 = 0
        push_sample(8'sd5);
        check(19'sd0, 1'b1, "Signed: x1=5, y=0");

        // Push x[2]=3: y = 2*3 + (-1)*5 + 3*10 = 6-5+30 = 31
        push_sample(8'sd3);
        check(19'sd31, 1'b1, "Signed: x2=3, y=31");

        // Push x[3]=-4: y = 2*(-4) + (-1)*3 + 3*5 = -8-3+15 = 4
        push_sample(-8'sd4);
        check(19'sd4, 1'b1, "Signed: x3=-4, y=4");

        // Test with negative data and coefficients
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Load coefficients: all = -1
        for (i = 0; i < 8; i = i + 1) begin
            load_coeff(i[2:0], -8'sd1);
        end

        // Push x[0]=127: y = (-1)*127 = -127
        push_sample(8'sd127);
        check(-19'sd127, 1'b1, "AllNeg: x0=127, y=-127");

        // Push x[1]=-128: y = (-1)*(-128) + (-1)*127 = 128-127 = 1
        push_sample(-8'sd128);
        check(19'sd1, 1'b1, "AllNeg: x1=-128, y=1");

        // Test simultaneous coefficient load and data valid
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Load coeff[0]=10
        load_coeff(3'd0, 8'sd10);

        // Simultaneously load coeff[1]=5 and push data=3
        coeff_addr = 3'd1; coeff_in = 8'sd5; coeff_we = 1;
        data_in = 8'sd3; data_valid = 1;
        @(posedge clk); #1;
        coeff_we = 0; data_valid = 0;
        // At the clock edge, the old coeff[1]=0 is used in the sum
        // So y = 10*3 + 0*0 + ... = 30
        check(19'sd30, 1'b1, "Simul coeff+data: coeff not yet effective");

        // Now coeff[1]=5. Push another sample=2
        // y = 10*2 + 5*3 = 20 + 15 = 35
        push_sample(8'sd2);
        check(19'sd35, 1'b1, "After coeff load: y=35");

        // Test max accumulation: 8 taps of 127*127
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        for (i = 0; i < 8; i = i + 1) begin
            load_coeff(i[2:0], 8'sd127);
        end

        for (i = 0; i < 8; i = i + 1) begin
            push_sample(8'sd127);
        end
        // After 8 samples of 127 with all coeff=127:
        // y = 8 * 127 * 127 = 8 * 16129 = 129032
        check(19'sd129032, 1'b1, "Max positive: 8*127*127=129032");

        // Test max negative: 8 taps of -128 * 127
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        for (i = 0; i < 8; i = i + 1) begin
            load_coeff(i[2:0], 8'sd127);
        end

        for (i = 0; i < 8; i = i + 1) begin
            push_sample(-8'sd128);
        end
        // y = 8 * (-128) * 127 = -130048
        check(-19'sd130048, 1'b1, "Max negative: 8*(-128)*127=-130048");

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
