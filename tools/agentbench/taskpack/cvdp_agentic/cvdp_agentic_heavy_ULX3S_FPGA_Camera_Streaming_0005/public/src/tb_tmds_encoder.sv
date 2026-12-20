module tb_tmds_encoder();

    // Parameters
    parameter CLK_PERIOD      = 10;     // 100 MHz clock
    parameter LONG_TEST_CYCLES = 1000;

    // Signals
    logic       clk;
    logic       DE;
    logic [7:0] D;
    logic       C1, C0;
    logic [9:0] q_out;

    int test_count  = 0;
    int error_count = 0;

    // Instantiate DUT
    tmds_encoder dut (
        .clk   (clk),
        .DE    (DE),
        .D     (D),
        .C1    (C1),
        .C0    (C0),
        .q_out (q_out)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    task check_outputs;
        begin
            $display("  Inputs:  DE=%b, D=%h, C1=%b, C0=%b", DE, D, C1, C0);
            $display("  Outputs: Got=%b", q_out);
        end
    endtask

    task test_control_periods;
        begin
            test_count++;
            $display("\n[TEST %0d] Starting test_control_periods...", test_count);
            
            DE = 0;
            for (int i = 0; i < 4; i++) begin
                {C1, C0} = i;
                #CLK_PERIOD;
                check_outputs();
                #CLK_PERIOD;
            end
            $display("[TEST %0d] Completed test_control_periods", test_count);
        end
    endtask

    task test_data_walking_ones;
        begin
            test_count++;
            $display("\n[TEST %0d] Starting test_data_walking_ones...", test_count);
            
            DE = 1;
            C1 = 0;
            C0 = 0;
            
            // Walking ones test
            for (int i = 0; i < 8; i++) begin
                D = (8'b1 << i);
                #CLK_PERIOD;
                check_outputs();
                #CLK_PERIOD;
            end
            
            // Walking ones with carry
            for (int i = 0; i < 8; i++) begin
                D = (8'b1 << i) | 8'h01;
                #CLK_PERIOD;
                check_outputs();
                #CLK_PERIOD;
            end
            $display("[TEST %0d] Completed test_data_walking_ones", test_count);
        end
    endtask

    task test_data_walking_zeros;
        begin
            test_count++;
            $display("\n[TEST %0d] Starting test_data_walking_zeros...", test_count);
            
            DE = 1;
            C1 = 0;
            C0 = 0;
            
            // Walking zeros test
            for (int i = 0; i < 8; i++) begin
                D = ~(8'b1 << i);
                #CLK_PERIOD;
                check_outputs();
                #CLK_PERIOD;
            end
            
            // Walking zeros with carry
            for (int i = 0; i < 8; i++) begin
                D = ~((8'b1 << i) | 8'h01);
                #CLK_PERIOD;
                check_outputs();
                #CLK_PERIOD;
            end
            $display("[TEST %0d] Completed test_data_walking_zeros", test_count);
        end
    endtask

    task test_data_special_patterns;
        begin
            test_count++;
            $display("\n[TEST %0d] Starting test_data_special_patterns...", test_count);
            
            DE = 1;
            C1 = 0;
            C0 = 0;
            
            // Special patterns that stress DC balance
            D = 8'h00; #CLK_PERIOD; check_outputs();
            D = 8'hFF; #CLK_PERIOD; check_outputs();
            D = 8'h55; #CLK_PERIOD; check_outputs();
            D = 8'hAA; #CLK_PERIOD; check_outputs();
            D = 8'h33; #CLK_PERIOD; check_outputs();
            D = 8'hCC; #CLK_PERIOD; check_outputs();
            D = 8'h0F; #CLK_PERIOD; check_outputs();
            D = 8'hF0; #CLK_PERIOD; check_outputs();
            D = 8'h7F; #CLK_PERIOD; check_outputs();
            D = 8'h80; #CLK_PERIOD; check_outputs();
            D = 8'h81; #CLK_PERIOD; check_outputs();
            D = 8'h7E; #CLK_PERIOD; check_outputs();
            
            $display("[TEST %0d] Completed test_data_special_patterns", test_count);
        end
    endtask

    task test_long_random_data;
        begin
            test_count++;
            $display("\n[TEST %0d] Starting test_long_random_data (%0d cycles)...", 
                    test_count, LONG_TEST_CYCLES);
            
            DE = 1;
            C1 = 0;
            C0 = 0;
            
            for (int i = 0; i < LONG_TEST_CYCLES; i++) begin
                D = $urandom;
                #CLK_PERIOD;
                check_outputs();
                
                // Periodic status update
                if (i % 100 == 0) begin
                    $display("[TEST %0d] Progress: %0d/%0d (Errors: %0d)", 
                            test_count, i, LONG_TEST_CYCLES, error_count);
                end
            end
            $display("[TEST %0d] Completed test_long_random_data", test_count);
        end
    endtask

    task test_mixed_transitions;
        begin
            test_count++;
            $display("\n[TEST %0d] Starting test_mixed_transitions...", test_count);
            
            // Test frequent transitions between control and data periods
            for (int i = 0; i < 50; i++) begin
                // Random control period
                DE = 0;
                {C1, C0} = $random;
                #CLK_PERIOD;
                check_outputs();
                
                // Random data period (1-5 cycles)
                DE = 1;
                repeat ($urandom_range(1, 5)) begin
                    D = $urandom;
                    #CLK_PERIOD;
                    check_outputs();
                end
            end
            $display("[TEST %0d] Completed test_mixed_transitions", test_count);
        end
    endtask

    task test_pseudo_video_stream;
        begin
            test_count++;
            $display("\n[TEST %0d] Starting test_pseudo_video_stream...", test_count);
            
            // Simulate a simple video stream with HSYNC/VSYNC
            // Vertical sync period
            DE = 0;
            C1 = 1; // VSYNC
            C0 = 0;
            repeat (10) begin
                #CLK_PERIOD;
                check_outputs();
            end
            
            // Vertical back porch (with HSYNC pulses)
            for (int i = 0; i < 20; i++) begin
                DE = 0;
                C1 = 0;
                C0 = 1; // HSYNC
                #CLK_PERIOD;
                check_outputs();
                
                C0 = 0;
                repeat(15) begin
                    #CLK_PERIOD;
                    check_outputs();
                end
            end
            
            // Active video with HSYNC/VSYNC inactive
            DE = 1;
            C1 = 0;
            C0 = 0;
            for (int line = 0; line < 10; line++) begin
                for (int pixel = 0; pixel < 100; pixel++) begin
                    D = (pixel + line) % 256;
                    #CLK_PERIOD;
                    check_outputs();
                end
                
                // HSYNC at end of line
                DE = 0;
                C0 = 1;
                #CLK_PERIOD;
                check_outputs();
                
                C0 = 0;
                #CLK_PERIOD;
                check_outputs();
            end
            
            // Vertical front porch
            DE = 0;
            C1 = 0;
            for (int i = 0; i < 10; i++) begin
                C0 = (i % 2); // Toggle HSYNC
                #CLK_PERIOD;
                check_outputs();
            end
            
            $display("[TEST %0d] Completed test_pseudo_video_stream", test_count);
        end
    endtask

    // =============================================
    // Main Test Sequence
    // =============================================
    initial begin
        $display("\nStarting TMDS Encoder Testbench");
        $display("===============================\n");
        
        // Initialize
        DE = 0;
        D  = 0;
        C1 = 0;
        C0 = 0;
        #(CLK_PERIOD*2);
        
        test_control_periods();
        test_data_walking_ones();
        test_data_walking_zeros();
        test_data_special_patterns();
        test_long_random_data();
        test_mixed_transitions();
        test_pseudo_video_stream();
        
        // Final summary
        $display("\nSimulation finished at time %0t", $time);
        $finish;
    end

endmodule
