module tb;

localparam TIMESTAMP_WIDTH  = 32;
localparam TIMESTAMP_OFFSET = (112+32);

logic              clk;
logic              rst;
logic [511:0]      rx_in_pkt_data;
logic              rx_in_pkt_valid;
logic              rx_in_pkt_ready;
logic              rx_in_pkt_sop;
logic              rx_in_pkt_eop;
logic [5:0]        rx_in_pkt_empty;
logic [511:0]      rx_out_pkt_data;
logic              rx_out_pkt_valid;
logic              rx_out_pkt_ready;
logic              rx_out_pkt_sop;
logic              rx_out_pkt_eop;
logic [5:0]        rx_out_pkt_empty;
logic [511:0]      tx_in_pkt_data;
logic              tx_in_pkt_valid;
logic              tx_in_pkt_ready;
logic              tx_in_pkt_sop;
logic              tx_in_pkt_eop;
logic [5:0]        tx_in_pkt_empty;
logic [511:0]      tx_out_pkt_data;
logic              tx_out_pkt_valid;
logic              tx_out_pkt_ready;
logic              tx_out_pkt_sop;
logic              tx_out_pkt_eop;
logic [5:0]        tx_out_pkt_empty;
timestamp_config_t conf_ts_data;
logic              conf_ts_valid;
logic              conf_ts_ready;

timestamp #(
    .TIMESTAMP_WIDTH (TIMESTAMP_WIDTH ),
    .TIMESTAMP_OFFSET(TIMESTAMP_OFFSET)
) uu_timestamp (
    .clk             (clk             ),
    .rst             (rst             ),
    .rx_in_pkt_data  (rx_in_pkt_data  ),
    .rx_in_pkt_valid (rx_in_pkt_valid ),
    .rx_in_pkt_ready (rx_in_pkt_ready ),
    .rx_in_pkt_sop   (rx_in_pkt_sop   ),
    .rx_in_pkt_eop   (rx_in_pkt_eop   ),
    .rx_in_pkt_empty (rx_in_pkt_empty ),
    .rx_out_pkt_data (rx_out_pkt_data ),
    .rx_out_pkt_valid(rx_out_pkt_valid),
    .rx_out_pkt_ready(rx_out_pkt_ready),
    .rx_out_pkt_sop  (rx_out_pkt_sop  ),
    .rx_out_pkt_eop  (rx_out_pkt_eop  ),
    .rx_out_pkt_empty(rx_out_pkt_empty),
    .tx_in_pkt_data  (tx_in_pkt_data  ),
    .tx_in_pkt_valid (tx_in_pkt_valid ),
    .tx_in_pkt_ready (tx_in_pkt_ready ),
    .tx_in_pkt_sop   (tx_in_pkt_sop   ),
    .tx_in_pkt_eop   (tx_in_pkt_eop   ),
    .tx_in_pkt_empty (tx_in_pkt_empty ),
    .tx_out_pkt_data (tx_out_pkt_data ),
    .tx_out_pkt_valid(tx_out_pkt_valid),
    .tx_out_pkt_ready(tx_out_pkt_ready),
    .tx_out_pkt_sop  (tx_out_pkt_sop  ),
    .tx_out_pkt_eop  (tx_out_pkt_eop  ),
    .tx_out_pkt_empty(tx_out_pkt_empty),
    .conf_ts_data    (conf_ts_data    ),
    .conf_ts_valid   (conf_ts_valid   ),
    .conf_ts_ready   (conf_ts_ready   )
);


// TB signals
bool test_result;
logic [511:0] exp_rx_pkt_data;
logic [511:0] exp_tx_pkt_data;
logic [TIMESTAMP_WIDTH-1:0] ctr;
logic [TIMESTAMP_WIDTH-1:0] ctr_sub;
logic [15:0] first16bits;
logic [15:0] last16bits;

initial begin
    $dumpfile("test.vcd");
    $dumpvars(0,tb);
end

always #5 clk = ~clk;

task Validate_Outputs(logic [511:0] expected_rx_out_pkt_data, logic [511:0] expected_tx_out_pkt_data);
    test_result = 0;

    if(rx_in_pkt_ready != rx_out_pkt_ready) begin
        test_result = 1;
        $error("FAIL! rx_in_pkt_ready was %h, and it was expected %h", rx_in_pkt_ready, rx_out_pkt_ready);
    end
    if(rx_out_pkt_valid != rx_in_pkt_valid) begin
        test_result = 1;
        $error("FAIL! rx_out_pkt_valid was %h, and it was expected %h", rx_out_pkt_valid, rx_in_pkt_valid);
    end
    if(rx_out_pkt_sop != rx_in_pkt_sop) begin
        test_result = 1;
        $error("FAIL! rx_out_pkt_sop was %h, and it was expected %h", rx_out_pkt_sop, rx_in_pkt_sop);
    end
    if(rx_out_pkt_eop != rx_in_pkt_eop) begin
        test_result = 1;
        $error("FAIL! rx_out_pkt_eop was %h, and it was expected %h", rx_out_pkt_eop, rx_in_pkt_eop);
    end
    if(rx_out_pkt_empty != rx_in_pkt_empty) begin
        test_result = 1;
        $error("FAIL! rx_out_pkt_empty was %h, and it was expected %h", rx_out_pkt_empty, rx_in_pkt_empty);
    end
    if(tx_in_pkt_ready != tx_out_pkt_ready) begin
        test_result = 1;
        $error("FAIL! tx_in_pkt_ready was %h, and it was expected %h", tx_in_pkt_ready, tx_out_pkt_ready);
    end

    if(tx_out_pkt_valid != tx_in_pkt_valid) begin
        test_result = 1;
        $error("FAIL! tx_out_pkt_valid was %h, and it was expected %h", tx_out_pkt_valid, tx_in_pkt_valid);
    end
    if(tx_out_pkt_sop != tx_in_pkt_sop) begin
        test_result = 1;
        $error("FAIL! tx_out_pkt_sop was %h, and it was expected %h", tx_out_pkt_sop, tx_in_pkt_sop);
    end
    if(tx_out_pkt_eop != tx_in_pkt_eop) begin
        test_result = 1;
        $error("FAIL! tx_out_pkt_eop was %h, and it was expected %h", tx_out_pkt_eop, tx_in_pkt_eop);
    end
    if(tx_out_pkt_empty != tx_in_pkt_empty) begin
        test_result = 1;
        $error("FAIL! tx_out_pkt_empty was %h, and it was expected %h", tx_out_pkt_empty, tx_in_pkt_empty);
    end
    if(conf_ts_ready != 1'b1) begin
        test_result = 1;
        $error("FAIL! conf_ts_ready was %h, and it was expected %h", conf_ts_ready, 1'b1);
    end
    if(rx_out_pkt_data != expected_rx_out_pkt_data) begin
        test_result = 1;
        $error("FAIL! rx_out_pkt_data was %h, and it was expected %h", rx_out_pkt_data, expected_rx_out_pkt_data);
    end
    if(tx_out_pkt_data != expected_tx_out_pkt_data) begin
        test_result = 1;
        $error("FAIL! tx_out_pkt_data was %h, and it was expected %h", tx_out_pkt_data, expected_tx_out_pkt_data);
    end
    if(test_result) begin
        $error("Test failed");
    end else begin
        $display("Test passed");
    end
endtask

task Set_Inputs(logic [TIMESTAMP_WIDTH-1:0] timestamp_counter_sub, logic input_rx_in_pkt_sop, logic input_tx_in_pkt_sop, logic enable, logic input_conf_ts_valid);
    rx_in_pkt_valid  = $urandom_range(0, 1);
    rx_in_pkt_eop    = $urandom_range(0, 1);
    rx_out_pkt_ready = $urandom_range(0, 1);
    tx_in_pkt_valid  = $urandom_range(0, 1);
    tx_in_pkt_eop    = $urandom_range(0, 1);
    tx_out_pkt_ready = $urandom_range(0, 1);
    rx_in_pkt_empty  = $urandom_range(0, 2**6-1);
    tx_in_pkt_empty  = $urandom_range(0, 2**6-1);
    tx_in_pkt_data   = {$urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                        $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                        $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                        $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1)};

    first16bits = $urandom_range(0,16);
    last16bits = $urandom_range(0,16);

    rx_in_pkt_data   = {first16bits               , $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                        $urandom_range(0, 2**32-1), timestamp_counter_sub     , $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                        $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                        $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                        last16bits};

    rx_in_pkt_sop = input_rx_in_pkt_sop;
    tx_in_pkt_sop = input_tx_in_pkt_sop;
    conf_ts_valid = input_conf_ts_valid;

    conf_ts_data.pad1      = {$urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                              $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1),
                              $urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1)};
    conf_ts_data.enable    = enable;
    conf_ts_data.pad2      = {$urandom_range(0, 2**32-1), $urandom_range(0, 2**31-1)};
    conf_ts_data.config_id = {$urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1)};
    conf_ts_data.signal    = {$urandom_range(0, 2**32-1), $urandom_range(0, 2**32-1)};
endtask

task Run_Test();
    ctr = 0;
    $display("\n  1- Test with random data and configuration interface enable set to 0.");
    // Run 10 tests with this configuration
    for(int i = 0; i < 10; i++) begin
        Set_Inputs(.timestamp_counter_sub($urandom_range(0,2**32-1)), .input_rx_in_pkt_sop($urandom_range(0,1)), .input_tx_in_pkt_sop($urandom_range(0,1)), .enable(0), .input_conf_ts_valid($urandom_range(0,1)));
        @(negedge clk);
        ctr = ctr+1;
        // Without the enable, no changes are expected in the outputs
        Validate_Outputs(.expected_rx_out_pkt_data(rx_in_pkt_data), .expected_tx_out_pkt_data(tx_in_pkt_data));
    end

    $display("\n  2- Test with random data and conf_ts_valid set to 0.");
    // Run 10 tests with this configuration
    for(int i = 0; i < 10; i++) begin
        Set_Inputs(.timestamp_counter_sub($urandom_range(0,2**32-1)), .input_rx_in_pkt_sop($urandom_range(0,1)), .input_tx_in_pkt_sop($urandom_range(0,1)), .enable($urandom_range(0,1)), .input_conf_ts_valid(0));
        @(negedge clk);
        ctr = ctr+1;
        // Without the conf_ts_valid, no changes are expected in the outputs
        Validate_Outputs(.expected_rx_out_pkt_data(rx_in_pkt_data), .expected_tx_out_pkt_data(tx_in_pkt_data));
    end

    $display("\n  3- First set both conf_ts_valid and configuration interface enable to 1, then let conf_ts_valid always be 0. Other inputs randomized.");
    // Run 10 tests with this configuration
    for(int i = 0; i < 10; i++) begin
        if(i == 0) begin
            Set_Inputs(.timestamp_counter_sub($urandom_range(0,2**32-1)), .input_rx_in_pkt_sop($urandom_range(0,1)), .input_tx_in_pkt_sop($urandom_range(0,1)), .enable(1), .input_conf_ts_valid(1));
        end else begin
            Set_Inputs(.timestamp_counter_sub($urandom_range(0,2**32-1)), .input_rx_in_pkt_sop($urandom_range(0,1)), .input_tx_in_pkt_sop($urandom_range(0,1)), .enable($urandom_range(0,1)), .input_conf_ts_valid(0));
        end
        @(negedge clk);
        ctr = ctr+1;
        exp_rx_pkt_data = rx_in_pkt_data;
        exp_tx_pkt_data = tx_in_pkt_data;
        if(rx_in_pkt_sop) begin
            // This bits should be equal to the number of cycles since reset
            ctr_sub = ctr - rx_in_pkt_data[336+:32];
            exp_rx_pkt_data[336+:32] = ctr_sub;
        end
        if(tx_in_pkt_sop) begin
            // This bits should be equal to the number of cycles since reset minus the timestamp_counter_sub
            exp_tx_pkt_data[336+:32] = ctr;
        end
        Validate_Outputs(.expected_rx_out_pkt_data(exp_rx_pkt_data), .expected_tx_out_pkt_data(exp_tx_pkt_data));
    end

endtask

initial begin
    clk = 0;
    rst = 0;
    // Set inputs to 0
    Set_Inputs(.timestamp_counter_sub(0), .input_rx_in_pkt_sop(0), .input_tx_in_pkt_sop(0), .enable(0), .input_conf_ts_valid(0));
    @(negedge clk);
    rst = 1;
    @(negedge clk);
    rst = 0;
    $display("-------------------");
    $display("Reset test");
    Validate_Outputs(.expected_rx_out_pkt_data(rx_in_pkt_data), .expected_tx_out_pkt_data(tx_in_pkt_data));

    $display("-------------------");
    $display("Run test");
    Run_Test();
    $display("-------------------");
                    
    @(negedge clk);

    $finish();
end

endmodule
