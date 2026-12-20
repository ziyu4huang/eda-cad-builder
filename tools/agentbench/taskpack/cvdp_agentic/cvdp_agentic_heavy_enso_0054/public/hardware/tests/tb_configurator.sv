module tb;

logic               clk;
logic               rst;
config_flit_t       in_config_data;
logic               in_config_valid;
logic               in_config_ready;
flow_table_config_t out_conf_ft_data;
logic               out_conf_ft_valid;
logic               out_conf_ft_ready;
timestamp_config_t  out_conf_ts_data;
logic               out_conf_ts_valid;
logic               out_conf_ts_ready;
rate_limit_config_t out_conf_rl_data;
logic               out_conf_rl_valid;
logic               out_conf_rl_ready;

configurator uu_configurator(
    .clk              (clk              ),
    .rst              (rst              ),
    .in_config_data   (in_config_data   ),
    .in_config_valid  (in_config_valid  ),
    .in_config_ready  (in_config_ready  ),
    .out_conf_ft_data (out_conf_ft_data ),
    .out_conf_ft_valid(out_conf_ft_valid),
    .out_conf_ft_ready(out_conf_ft_ready),
    .out_conf_ts_data (out_conf_ts_data ),
    .out_conf_ts_valid(out_conf_ts_valid),
    .out_conf_ts_ready(out_conf_ts_ready),
    .out_conf_rl_data (out_conf_rl_data ),
    .out_conf_rl_valid(out_conf_rl_valid),
    .out_conf_rl_ready(out_conf_rl_ready)
);

// TB signals
bool test_result;

initial begin
    $dumpfile("test.vcd");
    $dumpvars(0,tb);
end

always #5 clk = ~clk;

task Set_Inputs(logic [63:0] config_id, logic config_valid, logic conf_ft_ready, logic conf_ts_ready, logic conf_rl_ready);
    // Besides config_id, all data from in_config_data can be random
    in_config_data.pad       = {$urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                                $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                                $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1)};
    in_config_data.config_id = config_id;
    in_config_data.signal    = {$urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1)};
    in_config_valid          = config_valid;
    out_conf_ft_ready        = conf_ft_ready;
    out_conf_ts_ready        = conf_ts_ready;
    out_conf_rl_ready        = conf_rl_ready;
endtask

task Validate_Outputs(logic config_ready, logic conf_ft_valid, logic conf_ts_valid, logic conf_rl_valid);
    test_result = 0;

    if(RATE_LIMIT_CONFIG_ID != 3) begin
        test_result = 1;
        $error("FAIL! RATE_LIMIT_CONFIG_ID is different than 3.");
    end
    if(in_config_ready !== config_ready) begin
        test_result = 1;
        $error("FAIL! in_config_ready received value was %d, and the expected value was %d", in_config_ready, config_ready);
    end
    if(out_conf_ft_data !== in_config_data) begin
        test_result = 1;
        $error("FAIL! out_conf_ft_data received value was %d, and the expected value was %d", out_conf_ft_data, in_config_data);
    end
    if(out_conf_ts_data !== in_config_data) begin
        test_result = 1;
        $error("FAIL! out_conf_ts_data received value was %d, and the expected value was %d", out_conf_ts_data, in_config_data);
    end
    if(out_conf_rl_data !== in_config_data) begin
        test_result = 1;
        $error("FAIL! out_conf_rl_data received value was %d, and the expected value was %d", out_conf_rl_data, in_config_data);
    end
    if(out_conf_ft_valid !== conf_ft_valid) begin
        test_result = 1;
        $error("FAIL! out_conf_ft_valid received value was %d, and the expected value was %d", out_conf_ft_valid, conf_ft_valid);
    end
    if(out_conf_ts_valid !== conf_ts_valid) begin
        test_result = 1;
        $error("FAIL! out_conf_ts_valid received value was %d, and the expected value was %d", out_conf_ts_valid, conf_ts_valid);
    end
    if(out_conf_rl_valid !== conf_rl_valid) begin
        test_result = 1;
        $error("FAIL! out_conf_rl_valid received value was %d, and the expected value was %d", out_conf_rl_valid, conf_rl_valid);
    end

    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end
endtask

task Run_Test();
    $display(" 1- Test with in_config_valid == 0. All other inputs at a random value.");
    for(int i = 0; i < 10; i++) begin
        Set_Inputs(.config_id({$urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1)}), .config_valid(0), .conf_ft_ready($urandom_range(0, 1)), .conf_ts_ready($urandom_range(0, 1)), .conf_rl_ready($urandom_range(0,1)));
        // Since the code is fully combinational, no need to wait for a clock border. Let's wait #1 time unit to be able to analyze it in the waveform
        #1;
        Validate_Outputs(.config_ready(out_conf_ft_ready & out_conf_ts_ready & out_conf_rl_ready), .conf_ft_valid(0), .conf_ts_valid(0), .conf_rl_valid(0));
    end

    $display(" 2- Test with in_config_valid == 1. config_id different than FLOW_TABLE_CONFIG_ID, TIMESTAMP_CONFIG_ID and RATE_LIMIT_CONFIG_ID");
    for(int i = 0; i < 10; i++) begin
        Set_Inputs(.config_id({$urandom_range(0, 2**32-1), $urandom_range(4, 2**32-1)}), .config_valid(1), .conf_ft_ready($urandom_range(0, 1)), .conf_ts_ready($urandom_range(0, 1)), .conf_rl_ready($urandom_range(0,1)));
        // Since the code is fully combinational, no need to wait for a clock border. Let's wait #1 time unit to be able to analyze it in the waveform
        #1;
        Validate_Outputs(.config_ready(out_conf_ft_ready & out_conf_ts_ready & out_conf_rl_ready), .conf_ft_valid(0), .conf_ts_valid(0), .conf_rl_valid(0));
    end

    $display(" 3- Test with in_config_valid == 1. config_id equal to FLOW_TABLE_CONFIG_ID");
    for(int i = 0; i < 10; i++) begin
        Set_Inputs(.config_id(FLOW_TABLE_CONFIG_ID), .config_valid(1), .conf_ft_ready($urandom_range(0, 1)), .conf_ts_ready($urandom_range(0, 1)), .conf_rl_ready($urandom_range(0,1)));
        // Since the code is fully combinational, no need to wait for a clock border. Let's wait #1 time unit to be able to analyze it in the waveform
        #1;
        Validate_Outputs(.config_ready(out_conf_ft_ready & out_conf_ts_ready & out_conf_rl_ready), .conf_ft_valid(1), .conf_ts_valid(0), .conf_rl_valid(0));
    end

    $display(" 4- Test with in_config_valid == 1. config_id equal to TIMESTAMP_CONFIG_ID");
    for(int i = 0; i < 10; i++) begin
        Set_Inputs(.config_id(TIMESTAMP_CONFIG_ID), .config_valid(1), .conf_ft_ready($urandom_range(0, 1)), .conf_ts_ready($urandom_range(0, 1)), .conf_rl_ready($urandom_range(0,1)));
        // Since the code is fully combinational, no need to wait for a clock border. Let's wait #1 time unit to be able to analyze it in the waveform
        #1;
        Validate_Outputs(.config_ready(out_conf_ft_ready & out_conf_ts_ready & out_conf_rl_ready), .conf_ft_valid(0), .conf_ts_valid(1), .conf_rl_valid(0));
    end

    $display(" 5- Test with in_config_valid == 1. config_id equal to RATE_LIMIT_CONFIG_ID");
    for(int i = 0; i < 10; i++) begin
        Set_Inputs(.config_id(RATE_LIMIT_CONFIG_ID), .config_valid(1), .conf_ft_ready($urandom_range(0, 1)), .conf_ts_ready($urandom_range(0, 1)), .conf_rl_ready($urandom_range(0,1)));
        // Since the code is fully combinational, no need to wait for a clock border. Let's wait #1 time unit to be able to analyze it in the waveform
        #1;
        Validate_Outputs(.config_ready(out_conf_ft_ready & out_conf_ts_ready & out_conf_rl_ready), .conf_ft_valid(0), .conf_ts_valid(0), .conf_rl_valid(1));
    end
endtask

initial begin
    clk = 0;
    rst = 0;
    // Set inputs to 0
    Set_Inputs(.config_id(0), .config_valid(0), .conf_ft_ready(0), .conf_ts_ready(0), .conf_rl_ready(0));
    @(negedge clk);
    rst = 1;
    @(negedge clk);
    rst = 0;

    $display("-------------------");
    $display("Run test");
    Run_Test();
    $display("-------------------");

    @(negedge clk);

    $finish();
end

endmodule
