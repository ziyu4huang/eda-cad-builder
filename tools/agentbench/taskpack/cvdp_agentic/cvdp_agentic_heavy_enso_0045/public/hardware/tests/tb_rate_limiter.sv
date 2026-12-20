module tb;

logic               clk;
logic               rst;
logic [511:0]       in_pkt_data;
logic               in_pkt_valid;
logic               in_pkt_ready;
logic               in_pkt_sop;
logic               in_pkt_eop;
logic [5:0]         in_pkt_empty;
logic [511:0]       out_pkt_data;
logic               out_pkt_valid;
logic               out_pkt_ready;
logic               out_pkt_sop;
logic               out_pkt_eop;
logic [5:0]         out_pkt_empty;
rate_limit_config_t conf_rl_data;
logic               conf_rl_valid;
logic               conf_rl_ready;

rate_limiter uu_rate_limiter (
    .clk          (clk          ),
    .rst          (rst          ),
    .in_pkt_data  (in_pkt_data  ),
    .in_pkt_valid (in_pkt_valid ),
    .in_pkt_ready (in_pkt_ready ),
    .in_pkt_sop   (in_pkt_sop   ),
    .in_pkt_eop   (in_pkt_eop   ),
    .in_pkt_empty (in_pkt_empty ),
    .out_pkt_data (out_pkt_data ),
    .out_pkt_valid(out_pkt_valid),
    .out_pkt_ready(out_pkt_ready),
    .out_pkt_sop  (out_pkt_sop  ),
    .out_pkt_eop  (out_pkt_eop  ),
    .out_pkt_empty(out_pkt_empty),
    .conf_rl_data (conf_rl_data ),
    .conf_rl_valid(conf_rl_valid),
    .conf_rl_ready(conf_rl_ready)
);

// TB signals
bool test_result;

initial begin
    $dumpfile("test.vcd");
    $dumpvars(0,tb);
end

always #5 clk = ~clk;

task Set_Inputs(logic i_pkt_valid, logic o_pkt_ready, logic enable, logic [15:0] numerator, logic [15:0] denominator, logic conf_valid);
    in_pkt_data              = {$urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                                $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                                $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                                $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1)};
    in_pkt_valid             = i_pkt_valid;
    in_pkt_sop               = $urandom_range(0, 1);
    in_pkt_eop               = $urandom_range(0, 1);
    in_pkt_empty             = $urandom_range(0, 2**6-1);
    out_pkt_ready            = o_pkt_ready;
    conf_rl_data.pad1        = {$urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                                $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                                $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1)};
    conf_rl_data.enable      = enable;
    conf_rl_data.pad2        = $urandom_range(0, 2**31-1);
    conf_rl_data.numerator   = numerator;
    conf_rl_data.denominator = denominator;
    conf_rl_data.config_id   = {$urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1)};
    conf_rl_data.signal      = {$urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1)};
    conf_rl_valid            = conf_valid;
endtask

task Validate_Outputs(logic i_pkt_ready, logic o_pkt_valid);
    if(in_pkt_ready !== i_pkt_ready) begin
        test_result = 1;
        $error("FAIL! in_pkt_ready was %h, and its expected value was %h", in_pkt_ready, i_pkt_ready);
    end
    if(out_pkt_valid !== o_pkt_valid) begin
        test_result = 1;
        $error("FAIL! out_pkt_valid was %h, and its expected value was %h", out_pkt_valid, o_pkt_valid);
    end
    if(conf_rl_ready !== 1'b1) begin
        test_result = 1;
        $error("FAIL! conf_rl_ready was %h, and its expected value was %h", conf_rl_ready, 1'b1);
    end
    if(out_pkt_sop !== in_pkt_sop) begin
        test_result = 1;
        $error("FAIL! out_pkt_sop was %h, and its expected value was %h", out_pkt_sop, in_pkt_sop);
    end
    if(out_pkt_eop !== in_pkt_eop) begin
        test_result = 1;
        $error("FAIL! out_pkt_eop was %h, and its expected value was %h", out_pkt_eop, in_pkt_eop);
    end
endtask

task Main_Test();
    // Until conf_rl_valid is asserted at least once, the outputs in_pkt_ready and out_pkt_valid should be equal to out_pkt_ready and in_pkt_valid.
    $display("  1- Test with conf_rl_valid at 0. Run 10 cycles of the test.");
    test_result = 0;
    for(int i = 0; i < 10; i++) begin
        Set_Inputs(.i_pkt_valid($urandom_range(0, 1)), .o_pkt_ready($urandom_range(0, 1)), .enable($urandom_range(0, 1)),
                   .numerator($urandom_range(0, 2**16-1)), .denominator($urandom_range(0, 2**16-1)), .conf_valid(0));
        @(negedge clk);
        Validate_Outputs(.i_pkt_ready(out_pkt_ready), .o_pkt_valid(in_pkt_valid));
    end
    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    // With conf_rl_valid at 1 and conf_rl_data.enable at 0, the outputs in_pkt_ready and out_pkt_valid should be equal to out_pkt_ready and in_pkt_valid.
    $display("  2- Test with conf_rl_valid at 1 and conf_rl_data.enable at 0. Run 10 cycles of the test.");
    test_result = 0;
    for(int i = 0; i < 10; i++) begin
        Set_Inputs(.i_pkt_valid($urandom_range(0, 1)), .o_pkt_ready($urandom_range(0, 1)), .enable(0),
                   .numerator($urandom_range(0, 2**16-1)), .denominator($urandom_range(0, 2**16-1)), .conf_valid(1));
        @(negedge clk);
        Validate_Outputs(.i_pkt_ready(out_pkt_ready), .o_pkt_valid(in_pkt_valid));
    end
    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    // When conf_rl_valid and conf_rl_data.enable are set in the same cycle, the numerator and denominator will be updated.
    $display("  3- Set both conf_rl_valid and conf_rl_data.enable to 1 for 1 cycle then set them to 0. Set the numerator to 5 and denominator to 7 for 1 cycle then randomize them. Run 15 cycles of the test.");
    test_result = 0;
    for(int i = 0; i < 15; i++) begin
        if (i == 0) begin
            Set_Inputs(.i_pkt_valid($urandom_range(0, 1)), .o_pkt_ready($urandom_range(0, 1)), .enable(1),
                       .numerator(5), .denominator(7), .conf_valid(1));
        end else begin
            Set_Inputs(.i_pkt_valid($urandom_range(0, 1)), .o_pkt_ready($urandom_range(0, 1)), .enable(0),
                       .numerator($urandom_range(0, 2**16-1)), .denominator($urandom_range(0, 2**16-1)), .conf_valid(0));
        end
        @(negedge clk);
        // 1 - For numerator cycles the output condition is the same
        // 2 - Then until the internal counter reaches the denominator, the output will be 0
        // 3 - For numerator cycles again, the condition comes back to be the the input value
        // 4 - Then again, until the internal counter reaches the denominator, the output will be 0
        // This cycle repeats until a new numerator and denominator are set or a new reset
        if(i < 5) begin
            Validate_Outputs(.i_pkt_ready(out_pkt_ready), .o_pkt_valid(in_pkt_valid));
        end else if(i < 7) begin
            Validate_Outputs(.i_pkt_ready(0), .o_pkt_valid(0));
        end else if(i < 12) begin
            Validate_Outputs(.i_pkt_ready(out_pkt_ready), .o_pkt_valid(in_pkt_valid));
        end else if(i < 14) begin
            Validate_Outputs(.i_pkt_ready(0), .o_pkt_valid(0));
        end else begin
            Validate_Outputs(.i_pkt_ready(out_pkt_ready), .o_pkt_valid(in_pkt_valid));
        end
    end
    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    // With conf_rl_valid at 0 and conf_rl_data.enable at 1, the outputs in_pkt_ready and out_pkt_valid should follow the previous test condition, with 1 cycle offset (given where it finished).
    $display("  4- Test with conf_rl_valid at 0 and conf_rl_data.enable at 1. Run 15 cycles of the test.");
    test_result = 0;
    for(int i = 0; i < 15; i++) begin
        Set_Inputs(.i_pkt_valid($urandom_range(0, 1)), .o_pkt_ready($urandom_range(0, 1)), .enable(1),
                   .numerator($urandom_range(0, 2**16-1)), .denominator($urandom_range(0, 2**16-1)), .conf_valid(0));
        @(negedge clk);
        if(i < 4) begin
            Validate_Outputs(.i_pkt_ready(out_pkt_ready), .o_pkt_valid(in_pkt_valid));
        end else if(i < 6) begin
            Validate_Outputs(.i_pkt_ready(0), .o_pkt_valid(0));
        end else if(i < 11) begin
            Validate_Outputs(.i_pkt_ready(out_pkt_ready), .o_pkt_valid(in_pkt_valid));
        end else if(i < 13) begin
            Validate_Outputs(.i_pkt_ready(0), .o_pkt_valid(0));
        end else begin
            Validate_Outputs(.i_pkt_ready(out_pkt_ready), .o_pkt_valid(in_pkt_valid));
        end
    end
    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    // With conf_rl_valid at 1 and conf_rl_data.enable at 0, the outputs in_pkt_ready and out_pkt_valid should follow the previous condition, now that there is a numerator and denominator in the equation.
    $display("  5- Test with conf_rl_valid at 1 and conf_rl_data.enable at 0. Run 10 cycles of the test.");
    test_result = 0;
    for(int i = 0; i < 10; i++) begin
        Set_Inputs(.i_pkt_valid($urandom_range(0, 1)), .o_pkt_ready($urandom_range(0, 1)), .enable(0),
                   .numerator($urandom_range(0, 2**16-1)), .denominator($urandom_range(0, 2**16-1)), .conf_valid(1));
        @(negedge clk);
        Validate_Outputs(.i_pkt_ready(out_pkt_ready), .o_pkt_valid(in_pkt_valid));
    end
    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    // Repeat test 3 with updated numerator and denominator values.
    $display("  6- Repeat test '3' with numerator = 4 and denominator = 2. Run 15 cycles of the test.");
    test_result = 0;
    for(int i = 0; i < 15; i++) begin
        if (i == 0) begin
            Set_Inputs(.i_pkt_valid($urandom_range(0, 1)), .o_pkt_ready($urandom_range(0, 1)), .enable(1),
                       .numerator(4), .denominator(2), .conf_valid(1));
        end else begin
            Set_Inputs(.i_pkt_valid($urandom_range(0, 1)), .o_pkt_ready($urandom_range(0, 1)), .enable(0),
                       .numerator($urandom_range(0, 2**16-1)), .denominator($urandom_range(0, 2**16-1)), .conf_valid(0));
        end
        @(negedge clk);
        // Now given that the denominator is smaller than the numerator, the output will always be equal to the input
        Validate_Outputs(.i_pkt_ready(out_pkt_ready), .o_pkt_valid(in_pkt_valid));
    end
    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    // Repeat test 3 with updated numerator and denominator values.
    $display("  7- Repeat test '3' with numerator = 4 and denominator = 0. Run 15 cycles of the test.");
    test_result = 0;
    for(int i = 0; i < 15; i++) begin
        if (i == 0) begin
            Set_Inputs(.i_pkt_valid($urandom_range(0, 1)), .o_pkt_ready($urandom_range(0, 1)), .enable(1),
                       .numerator(4), .denominator(0), .conf_valid(1));
        end else begin
            Set_Inputs(.i_pkt_valid($urandom_range(0, 1)), .o_pkt_ready($urandom_range(0, 1)), .enable(0),
                       .numerator($urandom_range(0, 2**16-1)), .denominator($urandom_range(0, 2**16-1)), .conf_valid(0));
        end
        @(negedge clk);
        // Now given that the denominator is smaller than the numerator, the output will always be equal to the input
        Validate_Outputs(.i_pkt_ready(out_pkt_ready), .o_pkt_valid(in_pkt_valid));
    end
    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

endtask

initial begin
    clk = 0;
    rst = 0;
    $display("-------------------");
    $display("Reset test");
    // Set inputs to 0
    Set_Inputs(.i_pkt_valid(0), .o_pkt_ready(0), .enable(0), .numerator(0), .denominator(0), .conf_valid(0));
    @(negedge clk);
    rst = 1;
    @(negedge clk);
    Validate_Outputs(.i_pkt_ready(0), .o_pkt_valid(0));
    rst = 0;

    $display("-------------------");
    $display("Main tests");
    Main_Test();
    $display("-------------------");

    @(negedge clk);

    $finish();
end

endmodule
