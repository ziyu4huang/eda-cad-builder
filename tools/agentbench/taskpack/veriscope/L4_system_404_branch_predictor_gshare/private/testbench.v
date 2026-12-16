`timescale 1ns/1ps

module tb_gshare_predictor;

    reg clk;
    reg rst;
    reg [7:0] pc;
    wire predict_taken;
    reg actual_taken;
    reg update_en;
    reg [7:0] update_pc;
    wire mispredict;

    gshare_predictor uut (
        .clk(clk),
        .rst(rst),
        .pc(pc),
        .predict_taken(predict_taken),
        .actual_taken(actual_taken),
        .update_en(update_en),
        .update_pc(update_pc),
        .mispredict(mispredict)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Reference model
    reg [3:0] ref_ghr;
    reg [1:0] ref_pht [0:15];
    integer k;

    task check_predict;
        input exp_taken;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (predict_taken === exp_taken) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - predict_taken=%b (exp %b)",
                         test_num, desc, predict_taken, exp_taken);
            end
        end
    endtask

    task check_mispredict;
        input exp_misp;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (mispredict === exp_misp) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - mispredict=%b (exp %b)",
                         test_num, desc, mispredict, exp_misp);
            end
        end
    endtask

    initial begin
        $display("Testing GShare Branch Predictor...");

        // Initialize
        rst = 1;
        pc = 8'd0; actual_taken = 0; update_en = 0; update_pc = 8'd0;
        ref_ghr = 4'd0;
        for (k = 0; k < 16; k = k + 1) ref_pht[k] = 2'b01;

        @(posedge clk); #1;
        @(posedge clk); #1;

        // After reset, GHR=0, PHT all=01. predict at pc=0: index=0^0=0, pht[0]=01, MSB=0
        pc = 8'd0;
        #1;
        check_predict(1'b0, "Reset: pc=0 predicts not-taken (PHT=01)");

        rst = 0;

        // Test 1: Update branch at pc=0 as taken (GHR=0, index=0)
        // PHT[0] = 01, predict not-taken, actual=taken -> mispredict
        update_pc = 8'd0; actual_taken = 1; update_en = 1;
        pc = 8'd0;
        #1;
        check_mispredict(1'b1, "Update pc=0 taken: mispredict (PHT[0]=01, pred=0, actual=1)");

        @(posedge clk); #1;
        update_en = 0;
        // After update: PHT[0] = 01+1 = 10, GHR = 0001
        // Predict at pc=0: index=0001^0000=0001, pht[1]=01, MSB=0
        pc = 8'd0;
        #1;
        check_predict(1'b0, "After 1 taken update: pc=0 -> index=1, PHT[1]=01, pred=0");

        // Predict at pc=1: index=0001^0001=0000, pht[0]=10, MSB=1
        pc = 8'd1;
        #1;
        check_predict(1'b1, "pc=1 -> index=0, PHT[0]=10, pred=taken");

        // Test 2: Update at pc=4 as taken. GHR=0001, index=0001^0100=0101=5
        // PHT[5]=01, predict not-taken, actual=taken -> mispredict
        update_pc = 8'd4; actual_taken = 1; update_en = 1;
        #1;
        check_mispredict(1'b1, "Update pc=4 taken: mispredict (PHT[5]=01)");

        @(posedge clk); #1;
        update_en = 0;
        // After: PHT[5] = 10, GHR = 0011

        // Test 3: Update at pc=0 as not-taken. GHR=0011, index=0011^0000=0011=3
        // PHT[3]=01, predict not-taken, actual=not-taken -> no mispredict
        update_pc = 8'd0; actual_taken = 0; update_en = 1;
        #1;
        check_mispredict(1'b0, "Update pc=0 not-taken: correct (PHT[3]=01, pred=0, actual=0)");

        @(posedge clk); #1;
        update_en = 0;
        // After: PHT[3] = 00, GHR = 0110

        // Test 4: Train branch at pc=8 to be strongly taken
        // GHR=0110, index=0110^1000=1110=14
        update_pc = 8'd8; actual_taken = 1; update_en = 1;
        @(posedge clk); #1;
        // GHR=1101, PHT[14]=10
        update_pc = 8'd8; actual_taken = 1; update_en = 1;
        // index = 1101^1000 = 0101 = 5. PHT[5] was 10.
        @(posedge clk); #1;
        // GHR=1011, PHT[5]=11
        update_en = 0;

        // Check strongly taken: PHT[5]=11. Predict with pc that hits index 5.
        // index = GHR^pc[3:0] = 1011^pc[3:0] = 5 means pc[3:0] = 1110 = 14
        pc = 8'd14;
        #1;
        check_predict(1'b1, "Strongly taken: PHT[5]=11, pred=1");

        // Test 5: Saturating counter test - decrement from 0 shouldn't go below 0
        // PHT[3]=00. Update with index that maps to 3: GHR=1011, pc[3:0]^1011=0011 => pc[3:0]=1000=8
        update_pc = 8'd8; actual_taken = 0; update_en = 1;
        // index = 1011^1000=0011=3, PHT[3]=00, decrement saturates at 0
        @(posedge clk); #1;
        update_en = 0;
        // GHR=0110, PHT[3] should still be 00

        // Verify by predicting something that hits PHT[3]
        // index = 0110^pc[3:0] = 3 => pc[3:0] = 0101 = 5
        pc = 8'd5;
        #1;
        check_predict(1'b0, "Saturate at 0: PHT[3]=00, pred=0");

        // Test 6: Saturating counter test - increment from 3 shouldn't go above 3
        // Need to find a PHT entry at 3. PHT[5]=11 from earlier.
        // index = 0110^pc[3:0] = 5 => pc[3:0] = 0011 = 3
        update_pc = 8'd3; actual_taken = 1; update_en = 1;
        // index = 0110^0011 = 0101 = 5, PHT[5]=11, increment saturates at 11
        @(posedge clk); #1;
        update_en = 0;
        // GHR=1101, PHT[5] should still be 11

        // Verify
        // index = 1101^pc[3:0] = 5 => pc[3:0] = 1000 = 8
        pc = 8'd8;
        #1;
        check_predict(1'b1, "Saturate at 3: PHT[5]=11, pred=1");

        // Test 7: GHR pattern test - check that history accumulates correctly
        // Reset and do a known sequence
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        ref_ghr = 4'd0;

        // Sequence: taken, taken, not-taken, taken
        // GHR after each: 0001, 0011, 0110, 1101
        update_pc = 8'd0; actual_taken = 1; update_en = 1;
        @(posedge clk); #1; // GHR=0001
        update_pc = 8'd0; actual_taken = 1; update_en = 1;
        @(posedge clk); #1; // GHR=0011
        update_pc = 8'd0; actual_taken = 0; update_en = 1;
        @(posedge clk); #1; // GHR=0110
        update_pc = 8'd0; actual_taken = 1; update_en = 1;
        @(posedge clk); #1; // GHR=1101
        update_en = 0;

        // Now GHR should be 1101. Check prediction at pc=0: index=1101^0000=1101=13
        // PHT[13] should be 01 (initial value, never written)
        pc = 8'd0;
        #1;
        check_predict(1'b0, "GHR=1101 after T,T,NT,T: pc=0 -> idx=13, PHT[13]=01, pred=0");

        // Check prediction at pc where index hits a trained entry
        // PHT[0] was updated during sequence:
        //   Step 1: GHR=0000, upd_pc=0, idx=0, taken: 01->10
        // So PHT[0]=10. index = 1101^pc[3:0] = 0 => pc[3:0] = 1101 = 13
        pc = 8'd13;
        #1;
        check_predict(1'b1, "GHR=1101: pc=13 -> idx=0, PHT[0]=10, pred=taken");

        // Test 8: Multiple predictions without update shouldn't change state
        pc = 8'd0; #1;
        begin : nochange_block
            reg pred_val;
            pred_val = predict_taken;
            @(posedge clk); #1;
            pc = 8'd5; #1;
            @(posedge clk); #1;
            pc = 8'd0; #1;
            test_num = test_num + 1;
            if (predict_taken === pred_val) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: Prediction changed without update", test_num);
            end
        end

        // Test 9: Verify upper PC bits are ignored (only pc[3:0] used)
        // pc=0 and pc=16 should give same prediction (same lower 4 bits)
        pc = 8'd0; #1;
        begin : upper_bits_block
            reg pred_0;
            pred_0 = predict_taken;
            pc = 8'd16; #1;
            test_num = test_num + 1;
            if (predict_taken === pred_0) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: pc=0 and pc=16 should give same prediction", test_num);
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
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
