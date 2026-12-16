`timescale 1ns/1ps

module tb_spi_clk_gen;

    reg clk, rst, enable;
    reg [2:0] div;
    wire sclk;

    spi_clk_gen uut(.clk(clk), .rst(rst), .enable(enable), .div(div), .sclk(sclk));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer i;
    integer edge_count;
    integer cycle_count;

    task check;
        input exp_sclk;
        input [255:0] msg;
        begin
            if (sclk === exp_sclk) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: sclk=%b, expected %b", msg, sclk, exp_sclk);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; enable = 0; div = 3'd0;
        #20;
        rst = 0;

        #10;
        check(1'b0, "sclk=0 after reset, enable=0");

        // ====== Test 1: div=0, divide by 2 ======
        // Toggle every 1 clock: sclk toggles each cycle
        div = 3'd0;
        enable = 1;
        // Cycle 1: counter=0==0 -> toggle sclk to 1, counter resets
        #10;
        check(1'b1, "div=0: sclk=1 after 1 cycle");
        // Cycle 2: toggle sclk to 0
        #10;
        check(1'b0, "div=0: sclk=0 after 2 cycles");
        // Cycle 3: toggle sclk to 1
        #10;
        check(1'b1, "div=0: sclk=1 after 3 cycles");
        // Cycle 4: toggle sclk to 0
        #10;
        check(1'b0, "div=0: sclk=0 after 4 cycles");

        // ====== Test 2: div=1, divide by 4 ======
        // Toggle every 2 clocks
        enable = 0;
        #10;
        check(1'b0, "sclk=0 after disable");

        div = 3'd1;
        enable = 1;
        // Cycle 1: counter=0, toggle_val=1, counter++ -> counter=1
        #10;
        check(1'b0, "div=1: sclk=0 after 1 cycle (counting)");
        // Cycle 2: counter=1==1 -> toggle to 1, reset counter
        #10;
        check(1'b1, "div=1: sclk=1 after 2 cycles (first toggle)");
        // Cycle 3: counter=0, counter++ -> 1
        #10;
        check(1'b1, "div=1: sclk=1 after 3 cycles (counting)");
        // Cycle 4: counter=1==1 -> toggle to 0
        #10;
        check(1'b0, "div=1: sclk=0 after 4 cycles (second toggle)");
        // Cycle 5-6: back to 1
        #10;
        check(1'b0, "div=1: sclk=0 after 5 cycles");
        #10;
        check(1'b1, "div=1: sclk=1 after 6 cycles");
        // Cycle 7-8: back to 0
        #10;
        check(1'b1, "div=1: sclk=1 after 7 cycles");
        #10;
        check(1'b0, "div=1: sclk=0 after 8 cycles (full period)");

        // ====== Test 3: div=2, divide by 8 ======
        // Toggle every 4 clocks
        enable = 0;
        #10;
        div = 3'd2;
        enable = 1;
        // 4 cycles counting, then toggle
        #10; // counter 0->1
        check(1'b0, "div=2: sclk=0 after 1 cycle");
        #10; // counter 1->2
        check(1'b0, "div=2: sclk=0 after 2 cycles");
        #10; // counter 2->3
        check(1'b0, "div=2: sclk=0 after 3 cycles");
        #10; // counter 3==3 -> toggle to 1, reset
        check(1'b1, "div=2: sclk=1 after 4 cycles (first toggle)");
        // 4 more cycles, toggle back to 0
        #10;
        check(1'b1, "div=2: sclk=1 after 5 cycles");
        #10;
        check(1'b1, "div=2: sclk=1 after 6 cycles");
        #10;
        check(1'b1, "div=2: sclk=1 after 7 cycles");
        #10;
        check(1'b0, "div=2: sclk=0 after 8 cycles (second toggle, full period)");

        // ====== Test 4: Enable/disable mid-operation ======
        enable = 0;
        #10;
        check(1'b0, "sclk=0 immediately after disable");
        #10;
        check(1'b0, "sclk stays 0 while disabled");

        // Re-enable with div=0
        div = 3'd0;
        enable = 1;
        #10;
        check(1'b1, "re-enabled div=0: sclk=1 (fresh start)");
        #10;
        check(1'b0, "re-enabled div=0: sclk=0");

        // ====== Test 5: Reset while enabled ======
        rst = 1;
        #10;
        check(1'b0, "sclk=0 during reset");
        rst = 0;
        #10;
        check(1'b1, "sclk resumes after reset release");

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
