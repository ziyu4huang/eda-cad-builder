`timescale 1ns/1ps

module tb_prescaler_config;

    reg clk, rst;
    reg [1:0] div_sel;
    wire clk_out;

    prescaler_config uut(.clk(clk), .rst(rst), .div_sel(div_sel), .clk_out(clk_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    // Count rising edges of clk_out over a window
    integer edge_count;
    reg prev_clk_out;

    task count_edges;
        input integer num_clk_cycles;
        integer j;
        begin
            edge_count = 0;
            prev_clk_out = clk_out;
            for (j = 0; j < num_clk_cycles; j = j + 1) begin
                @(posedge clk);
                #1;
                if (clk_out && !prev_clk_out)
                    edge_count = edge_count + 1;
                prev_clk_out = clk_out;
            end
        end
    endtask

    task check_val;
        input exp_val;
        input [255:0] msg;
        begin
            if (clk_out === exp_val) begin
                $display("[PASS] %0s: clk_out=%b", msg, clk_out);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: clk_out=%b (exp %b)", msg, clk_out, exp_val);
                fail_count = fail_count + 1;
            end
        end
    endtask

    task check_edges;
        input integer exp_edges;
        input [255:0] msg;
        begin
            if (edge_count == exp_edges) begin
                $display("[PASS] %0s: %0d edges", msg, edge_count);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: %0d edges (exp %0d)", msg, edge_count, exp_edges);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; div_sel = 2'b00;
        #20;
        rst = 0;
        #1;

        // ====== Test 1: Divide by 2 (div_sel=01) ======
        div_sel = 2'b01;
        // After reset, counter=0, counter[0]=0 => clk_out=0
        #1;
        check_val(1'b0, "div2: initial clk_out=0 after reset");

        // Run 16 clk cycles, expect 8 rising edges on clk_out (div by 2)
        count_edges(16);
        check_edges(8, "div2: 8 rising edges in 16 clk cycles");

        // ====== Test 2: Divide by 4 (div_sel=10) ======
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        div_sel = 2'b10;
        #1;
        check_val(1'b0, "div4: initial clk_out=0 after reset");

        // Run 16 clk cycles, expect 4 rising edges (div by 4)
        count_edges(16);
        check_edges(4, "div4: 4 rising edges in 16 clk cycles");

        // ====== Test 3: Divide by 8 (div_sel=11) ======
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        div_sel = 2'b11;
        #1;
        check_val(1'b0, "div8: initial clk_out=0 after reset");

        // Run 16 clk cycles, expect 2 rising edges (div by 8)
        count_edges(16);
        check_edges(2, "div8: 2 rising edges in 16 clk cycles");

        // Run 32 clk cycles, expect 4 rising edges
        count_edges(32);
        check_edges(4, "div8: 4 rising edges in 32 clk cycles");

        // ====== Test 4: Verify div-by-2 waveform detail ======
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        div_sel = 2'b01;

        // counter starts at 0 -> counter[0]=0
        @(posedge clk); #1;  // counter=1, counter[0]=1
        check_val(1'b1, "div2 detail: counter=1, clk_out=1");

        @(posedge clk); #1;  // counter=2, counter[0]=0
        check_val(1'b0, "div2 detail: counter=2, clk_out=0");

        @(posedge clk); #1;  // counter=3, counter[0]=1
        check_val(1'b1, "div2 detail: counter=3, clk_out=1");

        @(posedge clk); #1;  // counter=4, counter[0]=0
        check_val(1'b0, "div2 detail: counter=4, clk_out=0");

        // ====== Test 5: Verify div-by-4 waveform detail ======
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        div_sel = 2'b10;

        // counter[1] pattern: 0,0,1,1,0,0,1,1,...
        @(posedge clk); #1;  // counter=1, counter[1]=0
        check_val(1'b0, "div4 detail: counter=1, clk_out=0");

        @(posedge clk); #1;  // counter=2, counter[1]=1
        check_val(1'b1, "div4 detail: counter=2, clk_out=1");

        @(posedge clk); #1;  // counter=3, counter[1]=1
        check_val(1'b1, "div4 detail: counter=3, clk_out=1");

        @(posedge clk); #1;  // counter=4, counter[1]=0
        check_val(1'b0, "div4 detail: counter=4, clk_out=0");

        @(posedge clk); #1;  // counter=5, counter[1]=0
        check_val(1'b0, "div4 detail: counter=5, clk_out=0");

        @(posedge clk); #1;  // counter=6, counter[1]=1
        check_val(1'b1, "div4 detail: counter=6, clk_out=1");

        // ====== Test 6: Verify div-by-8 waveform detail ======
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        div_sel = 2'b11;

        // counter[2] pattern: 0,0,0,0,1,1,1,1,0,0,0,0,...
        @(posedge clk); #1; check_val(1'b0, "div8: counter=1, low");
        @(posedge clk); #1; check_val(1'b0, "div8: counter=2, low");
        @(posedge clk); #1; check_val(1'b0, "div8: counter=3, low");
        @(posedge clk); #1; check_val(1'b1, "div8: counter=4, high");
        @(posedge clk); #1; check_val(1'b1, "div8: counter=5, high");
        @(posedge clk); #1; check_val(1'b1, "div8: counter=6, high");
        @(posedge clk); #1; check_val(1'b1, "div8: counter=7, high");
        @(posedge clk); #1; check_val(1'b0, "div8: counter=0, low (wrap)");

        // ====== Test 7: Dynamic div_sel change ======
        // Switch from div8 to div2 without reset
        div_sel = 2'b01;
        @(posedge clk); #1;  // counter continues
        // Just verify it produces a valid output
        if (clk_out === 1'b0 || clk_out === 1'b1) begin
            $display("[PASS] dynamic switch: clk_out=%b (valid)", clk_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] dynamic switch: clk_out=%b (invalid)", clk_out);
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
