module tb;

// Interface signals
logic                     clk;
logic                     rst;
logic                     eth_sop;
logic                     eth_eop;
logic [511:0]             eth_data;
logic [5:0]               eth_empty;
logic                     eth_valid;
logic [PKTBUF_AWIDTH-1:0] pkt_buffer_address;
logic                     pkt_buffer_write;
flit_t                    pkt_buffer_writedata;
logic [PKT_AWIDTH-1:0]    emptylist_out_data;
logic                     emptylist_out_valid;
logic                     emptylist_out_ready;
logic                     pkt_sop;
logic                     pkt_eop;
logic                     pkt_valid;
logic [511:0]             pkt_data;
logic [5:0]               pkt_empty;
logic                     pkt_ready;
logic                     meta_valid;
metadata_t                meta_data;
logic                     meta_ready;

input_comp uu_input_comp(
    .clk                 (clk                 ),
    .rst                 (rst                 ),
    .eth_sop             (eth_sop             ),
    .eth_eop             (eth_eop             ),
    .eth_data            (eth_data            ),
    .eth_empty           (eth_empty           ),
    .eth_valid           (eth_valid           ),
    .pkt_buffer_address  (pkt_buffer_address  ),
    .pkt_buffer_write    (pkt_buffer_write    ),
    .pkt_buffer_writedata(pkt_buffer_writedata),
    .emptylist_out_data  (emptylist_out_data  ),
    .emptylist_out_valid (emptylist_out_valid ),
    .emptylist_out_ready (emptylist_out_ready ),
    .pkt_sop             (pkt_sop             ),
    .pkt_eop             (pkt_eop             ),
    .pkt_valid           (pkt_valid           ),
    .pkt_data            (pkt_data            ),
    .pkt_empty           (pkt_empty           ),
    .pkt_ready           (pkt_ready           ),
    .meta_valid          (meta_valid          ),
    .meta_data           (meta_data           ),
    .meta_ready          (meta_ready          )
);

// TB signals
bool test_result;
logic [511:0] unchanged_pkt_data;
logic [PKT_AWIDTH-1:0] unchanged_emptylist_out_data;
logic [PKT_AWIDTH-1:0] last_emptylist_out_data;
logic [PKTBUF_AWIDTH-1:0] last_pkt_buffer_address;
logic [PKT_AWIDTH-1:0]    unchanged_pkt_id;
logic [4:0]               flits;
flit_t expected_pkt_buffer_writedata;
flit_t previous_pkt_buffer_writedata;

initial begin
    $dumpfile("test.vcd");
    $dumpvars(0,tb);
end

always #5 clk = ~clk;

task SetInputs (
    logic                  in_eth_sop,
    logic                  in_eth_eop,
    logic [511:0]          in_eth_data,
    logic [5:0]            in_eth_empty,
    logic                  in_eth_valid,
    logic [PKT_AWIDTH-1:0] in_emptylist_out_data,
    logic                  in_emptylist_out_valid
);
    eth_sop             = in_eth_sop;
    eth_eop             = in_eth_eop;
    eth_data            = in_eth_data;
    eth_empty           = in_eth_empty;
    eth_valid           = in_eth_valid;
    emptylist_out_data  = in_emptylist_out_data;
    emptylist_out_valid = in_emptylist_out_valid;

    // Unused
    pkt_ready           = $urandom_range(0, 1);
    meta_ready          = $urandom_range(0, 1);
endtask

task ValidateTest(
    logic [PKTBUF_AWIDTH-1:0] out_pkt_buffer_address,
    logic                     out_pkt_buffer_write,
    logic                     pkt_buffer_writedata_sop,
    logic                     pkt_buffer_writedata_eop,
    logic [5:0]               pkt_buffer_writedata_empty,
    logic [511:0]             pkt_buffer_writedata_data,
    logic                     out_pkt_sop,
    logic                     out_pkt_eop,
    logic                     out_pkt_valid,
    logic [511:0]             out_pkt_data,
    logic                     out_meta_valid,
    logic [PKT_AWIDTH-1:0]    meta_data_pktID,
    logic [4:0]               meta_data_flits
);
    if(pkt_buffer_address !== out_pkt_buffer_address) begin
        test_result = 1;
        $error("FAIL! Expected pkt_buffer_address was %h, received %h", out_pkt_buffer_address, pkt_buffer_address);
    end
    if(pkt_buffer_write !== out_pkt_buffer_write) begin
        test_result = 1;
        $error("FAIL! Expected pkt_buffer_write was %h, received %h", out_pkt_buffer_write, pkt_buffer_write);
    end
    if(pkt_sop !== out_pkt_sop) begin
        test_result = 1;
        $error("FAIL! Expected pkt_sop was %h, received %h", out_pkt_sop, pkt_sop);
    end
    if(pkt_eop !== out_pkt_eop) begin
        test_result = 1;
        $error("FAIL! Expected pkt_eop was %h, received %h", out_pkt_eop, pkt_eop);
    end
    if(pkt_valid !== out_pkt_valid) begin
        test_result = 1;
        $error("FAIL! Expected pkt_valid was %h, received %h", out_pkt_valid, pkt_valid);
    end
    if(pkt_data !== out_pkt_data) begin
        test_result = 1;
        $error("FAIL! Expected pkt_data was %h, received %h", out_pkt_data, pkt_data);
    end
    if(meta_valid !== out_meta_valid) begin
        test_result = 1;
        $error("FAIL! Expected meta_valid was %h, received %h", out_meta_valid, meta_valid);
    end
    if(pkt_buffer_writedata.sop !== pkt_buffer_writedata_sop) begin
        test_result = 1;
        $error("FAIL! Expected pkt_buffer_writedata.sop was %h, received %h", pkt_buffer_writedata_sop, pkt_buffer_writedata.sop);
    end
    if(pkt_buffer_writedata.eop !== pkt_buffer_writedata_eop) begin
        test_result = 1;
        $error("FAIL! Expected pkt_buffer_writedata.eop was %h, received %h", pkt_buffer_writedata_eop, pkt_buffer_writedata.eop);
    end
    if(pkt_buffer_writedata.empty !== pkt_buffer_writedata_empty) begin
        test_result = 1;
        $error("FAIL! Expected pkt_buffer_writedata.empty was %h, received %h", pkt_buffer_writedata_empty, pkt_buffer_writedata.empty);
    end
    if(pkt_buffer_writedata.data !== pkt_buffer_writedata_data) begin
        test_result = 1;
        $error("FAIL! Expected pkt_buffer_writedata.data was %h, received %h", pkt_buffer_writedata_data, pkt_buffer_writedata.data);
    end
    if(meta_data.pktID !== meta_data_pktID) begin
        test_result = 1;
        $error("FAIL! Expected meta_data.pktID was %h, received %h", meta_data_pktID, meta_data.pktID);
    end
    if(meta_data.flits !== meta_data_flits) begin
        test_result = 1;
        $error("FAIL! Expected meta_data.flits was %h, received %h", meta_data_flits, meta_data.flits);
    end


    if(emptylist_out_ready !== (eth_valid & eth_sop)) begin
        test_result = 1;
        $error("FAIL! Expected emptylist_out_ready was %h, received %h", (eth_valid & eth_sop), emptylist_out_ready);
    end
    if(pkt_empty !== 5'd0) begin
        test_result = 1;
        $error("FAIL! Expected pkt_empty was %h, received %h", 5'd0, pkt_empty);
    end
    if(meta_data.prot !== 8'd0) begin
        test_result = 1;
        $error("FAIL! Expected meta_data.prot was %h, received %h", 8'd0, meta_data.prot);
    end
    if(meta_data.tuple.sIP !== 32'd0) begin
        test_result = 1;
        $error("FAIL! Expected meta_data.tuple.sIP was %h, received %h", 32'd0, meta_data.tuple.sIP);
    end
    if(meta_data.tuple.dIP !== 32'd0) begin
        test_result = 1;
        $error("FAIL! Expected meta_data.tuple.dIP was %h, received %h", 32'd0, meta_data.tuple.dIP);
    end
    if(meta_data.tuple.sPort !== 16'd0) begin
        test_result = 1;
        $error("FAIL! Expected meta_data.tuple.sPort was %h, received %h", 16'd0, meta_data.tuple.sPort);
    end
    if(meta_data.tuple.dPort !== 16'd0) begin
        test_result = 1;
        $error("FAIL! Expected meta_data.tuple.dPort was %h, received %h", 16'd0, meta_data.tuple.dPort);
    end
    if(meta_data.len !== 16'd0) begin
        test_result = 1;
        $error("FAIL! Expected meta_data.len was %h, received %h", 16'd0, meta_data.len);
    end
    if(meta_data.tcp_flags !== 9'd0) begin
        test_result = 1;
        $error("FAIL! Expected meta_data.tcp_flags was %h, received %h", 9'd0, meta_data.tcp_flags);
    end
    if(meta_data.pkt_flags !== 3'd0) begin
        test_result = 1;
        $error("FAIL! Expected meta_data.pkt_flags was %h, received %h", 3'd0, meta_data.pkt_flags);
    end
    if(meta_data.pkt_queue_id !== 32'd0) begin
        test_result = 1;
        $error("FAIL! Expected meta_data.pkt_queue_id was %h, received %h", 32'd0, meta_data.pkt_queue_id);
    end
    if(meta_data.hash !== 32'd0) begin
        test_result = 1;
        $error("FAIL! Expected meta_data.hash was %h, received %h", 32'd0, meta_data.hash);
    end
    if(meta_data.padding !== 45'd0) begin
        test_result = 1;
        $error("FAIL! Expected meta_data.padding was %h, received %h", 45'd0, meta_data.padding);
    end
endtask

task MainTest();

    $display("    1- Test with eth_sop = 1, eth_valid = 1, emptylist_out_valid = 0.");
    test_result = 0;

    for(int i = 0; i < 10; i++) begin
        SetInputs (
            .in_eth_sop(1),
            .in_eth_eop(i%2),
            .in_eth_data(i+10),
            .in_eth_empty(i),
            .in_eth_valid(1),
            .in_emptylist_out_data(i+20),
            .in_emptylist_out_valid(0)
        );
        @(negedge clk);
        // Set all inputs to a random value to make sure that they are not influencing the output without a clock
        SetInputs (
            .in_eth_sop($urandom_range(0,1)),
            .in_eth_eop($urandom_range(0,1)),
            .in_eth_data($urandom_range(0,1000)),
            .in_eth_empty($urandom_range(0,1000)),
            .in_eth_valid($urandom_range(0,1)),
            .in_emptylist_out_data($urandom_range(0,100)),
            .in_emptylist_out_valid($urandom_range(0,1))
        );
        #1;
        if(i == 0) begin
            ValidateTest(
                .out_pkt_buffer_address(last_pkt_buffer_address),
                .out_pkt_buffer_write(0),
                .pkt_buffer_writedata_sop(0),
                .pkt_buffer_writedata_eop(0),
                .pkt_buffer_writedata_empty(0),
                .pkt_buffer_writedata_data(0),
                .out_pkt_sop(0),
                .out_pkt_eop(0),
                .out_pkt_valid(0),
                .out_pkt_data(i+10),
                .out_meta_valid(0),
                .meta_data_pktID(0),
                .meta_data_flits(0)
            );
        end else begin
            ValidateTest(
                .out_pkt_buffer_address(last_pkt_buffer_address),
                .out_pkt_buffer_write(0),
                .pkt_buffer_writedata_sop(1),
                .pkt_buffer_writedata_eop((i-1)%2),
                .pkt_buffer_writedata_empty(i-1),
                .pkt_buffer_writedata_data(i+9),
                .out_pkt_sop(0),
                .out_pkt_eop(0),
                .out_pkt_valid(0),
                .out_pkt_data(i+10),
                .out_meta_valid(0),
                .meta_data_pktID(0),
                .meta_data_flits(0)
            );
        end
    end

    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    $display("    2- Test with eth_sop = 1, eth_valid = 1, emptylist_out_valid = 1.");
    test_result = 0;

    last_emptylist_out_data = emptylist_out_data;
    flits = 1;

    for(int i = 0; i < 10; i++) begin
        SetInputs (
            .in_eth_sop(1),
            .in_eth_eop(i%2),
            .in_eth_data(i+10),
            .in_eth_empty(i),
            .in_eth_valid(1),
            .in_emptylist_out_data(i+20),
            .in_emptylist_out_valid(1)
        );
        @(negedge clk);
        unchanged_emptylist_out_data = emptylist_out_data;
        // Set all inputs to a random value to make sure that they are not influencing the output without a clock
        SetInputs (
            .in_eth_sop($urandom_range(0,1)),
            .in_eth_eop($urandom_range(0,1)),
            .in_eth_data($urandom_range(0,1000)),
            .in_eth_empty($urandom_range(0,1000)),
            .in_eth_valid($urandom_range(0,1)),
            .in_emptylist_out_data($urandom_range(0,100)),
            .in_emptylist_out_valid($urandom_range(0,1))
        );
        #1;
        if(i == 0) begin
            ValidateTest(
                .out_pkt_buffer_address(last_pkt_buffer_address),
                .out_pkt_buffer_write(0),
                .pkt_buffer_writedata_sop(1),
                .pkt_buffer_writedata_eop(1),
                .pkt_buffer_writedata_empty(9),
                .pkt_buffer_writedata_data(19),
                .out_pkt_sop(0),
                .out_pkt_eop(0),
                .out_pkt_valid(0),
                .out_pkt_data(i+10),
                .out_meta_valid(0),
                .meta_data_pktID(0),
                .meta_data_flits(0)
            );
        end else if(i%2) begin // eop = 0 in the previous clock. eop = 1 now
            ValidateTest(
                .out_pkt_buffer_address((last_emptylist_out_data << 5)),
                .out_pkt_buffer_write(1),
                .pkt_buffer_writedata_sop(1),
                .pkt_buffer_writedata_eop(0),
                .pkt_buffer_writedata_empty(i-1),
                .pkt_buffer_writedata_data(i+9),
                .out_pkt_sop(1),
                .out_pkt_eop(1),
                .out_pkt_valid(1),
                .out_pkt_data(i+10),
                .out_meta_valid(1),
                .meta_data_pktID(unchanged_emptylist_out_data),
                .meta_data_flits(1)
            );
        end else begin // eop = 1 in the previous clock. eop = 0 now
            ValidateTest(
                .out_pkt_buffer_address((last_emptylist_out_data << 5)),
                .out_pkt_buffer_write(1),
                .pkt_buffer_writedata_sop(1),
                .pkt_buffer_writedata_eop(1),
                .pkt_buffer_writedata_empty(i-1),
                .pkt_buffer_writedata_data(i+9),
                .out_pkt_sop(0),
                .out_pkt_eop(0),
                .out_pkt_valid(0),
                .out_pkt_data(i+10),
                .out_meta_valid(0),
                .meta_data_pktID(0),
                .meta_data_flits(0)
            );
        end

        last_emptylist_out_data = unchanged_emptylist_out_data;
    end

    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    $display("    3- Test with eth_sop = 0, eth_valid = 1, emptylist_out_valid = 0.");
    test_result = 0;

    unchanged_pkt_data = pkt_data;
    unchanged_pkt_id = unchanged_emptylist_out_data;

    for(int i = 0; i < 10; i++) begin
        flits = flits + 1;
        SetInputs (
            .in_eth_sop(0),
            .in_eth_eop(i%2),
            .in_eth_data(i+10),
            .in_eth_empty(i),
            .in_eth_valid(1),
            .in_emptylist_out_data(i+20),
            .in_emptylist_out_valid(0)
        );
        @(negedge clk);
        // Set all inputs to a random value to make sure that they are not influencing the output without a clock
        SetInputs (
            .in_eth_sop($urandom_range(0,1)),
            .in_eth_eop($urandom_range(0,1)),
            .in_eth_data($urandom_range(0,1000)),
            .in_eth_empty($urandom_range(0,1000)),
            .in_eth_valid($urandom_range(0,1)),
            .in_emptylist_out_data($urandom_range(0,100)),
            .in_emptylist_out_valid($urandom_range(0,1))
        );
        #1;
        if(i == 0) begin
            ValidateTest(
                .out_pkt_buffer_address(15'h03a0),
                .out_pkt_buffer_write(1),
                .pkt_buffer_writedata_sop(1),
                .pkt_buffer_writedata_eop(1),
                .pkt_buffer_writedata_empty(9),
                .pkt_buffer_writedata_data(19),
                .out_pkt_sop(0),
                .out_pkt_eop(0),
                .out_pkt_valid(0),
                .out_pkt_data(unchanged_pkt_data),
                .out_meta_valid(0),
                .meta_data_pktID(0),
                .meta_data_flits(0)
            );
        end else if(i%2) begin // eop = 0 in the previous clock. eop = 1 now
            ValidateTest(
                .out_pkt_buffer_address(15'h03a0 + i),
                .out_pkt_buffer_write(1),
                .pkt_buffer_writedata_sop(0),
                .pkt_buffer_writedata_eop((i-1)%2),
                .pkt_buffer_writedata_empty(i-1),
                .pkt_buffer_writedata_data(i+9),
                .out_pkt_sop(1),
                .out_pkt_eop(1),
                .out_pkt_valid(1),
                .out_pkt_data(unchanged_pkt_data),
                .out_meta_valid(1),
                .meta_data_pktID(unchanged_pkt_id),
                .meta_data_flits(flits)
            );
        end else begin
            ValidateTest(
                .out_pkt_buffer_address(15'h03a0 + i),
                .out_pkt_buffer_write(1),
                .pkt_buffer_writedata_sop(0),
                .pkt_buffer_writedata_eop((i-1)%2),
                .pkt_buffer_writedata_empty(i-1),
                .pkt_buffer_writedata_data(i+9),
                .out_pkt_sop(0),
                .out_pkt_eop(0),
                .out_pkt_valid(0),
                .out_pkt_data(unchanged_pkt_data),
                .out_meta_valid(0),
                .meta_data_pktID(0),
                .meta_data_flits(0)
            );
        end
    end

    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    $display("    4- Test with eth_valid = 0.");
    test_result = 0;
    last_pkt_buffer_address = 15'h03aa;

    for(int i = 0; i < 20; i++) begin
        SetInputs (
            .in_eth_sop($urandom_range(0,1)),
            .in_eth_eop($urandom_range(0,1)),
            .in_eth_data($urandom_range(0,1000)),
            .in_eth_empty($urandom_range(0,1000)),
            .in_eth_valid(0),
            .in_emptylist_out_data($urandom_range(0,1000)),
            .in_emptylist_out_valid($urandom_range(0,1))
        );
        expected_pkt_buffer_writedata = previous_pkt_buffer_writedata;
        previous_pkt_buffer_writedata.sop   = eth_sop;
        previous_pkt_buffer_writedata.eop   = eth_eop;
        previous_pkt_buffer_writedata.empty = eth_empty;
        previous_pkt_buffer_writedata.data  = eth_data;
        @(negedge clk);
        // Set all inputs to a random value to make sure that they are not influencing the output without a clock
        SetInputs (
            .in_eth_sop($urandom_range(0,1)),
            .in_eth_eop($urandom_range(0,1)),
            .in_eth_data($urandom_range(0,1000)),
            .in_eth_empty($urandom_range(0,1000)),
            .in_eth_valid($urandom_range(0,1)),
            .in_emptylist_out_data($urandom_range(0,100)),
            .in_emptylist_out_valid($urandom_range(0,1))
        );
        #1;
        if(i == 0) begin
            ValidateTest(
                .out_pkt_buffer_address(last_pkt_buffer_address),
                .out_pkt_buffer_write(1),
                .pkt_buffer_writedata_sop(0),
                .pkt_buffer_writedata_eop(1),
                .pkt_buffer_writedata_empty(9),
                .pkt_buffer_writedata_data(19),
                .out_pkt_sop(0),
                .out_pkt_eop(0),
                .out_pkt_valid(0),
                .out_pkt_data(19),
                .out_meta_valid(0),
                .meta_data_pktID(0),
                .meta_data_flits(0)
            );
        end else begin
            ValidateTest(
                .out_pkt_buffer_address(last_pkt_buffer_address),
                .out_pkt_buffer_write(0),
                .pkt_buffer_writedata_sop(expected_pkt_buffer_writedata.sop),
                .pkt_buffer_writedata_eop(expected_pkt_buffer_writedata.eop),
                .pkt_buffer_writedata_empty(expected_pkt_buffer_writedata.empty),
                .pkt_buffer_writedata_data(expected_pkt_buffer_writedata.data),
                .out_pkt_sop(0),
                .out_pkt_eop(0),
                .out_pkt_valid(0),
                .out_pkt_data(19),
                .out_meta_valid(0),
                .meta_data_pktID(0),
                .meta_data_flits(0)
            );
        end
    end

    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    $display("    5- Test to set pkt_buffer_write to 0.");
    test_result = 0;

    SetInputs (
        .in_eth_sop(1),
        .in_eth_eop(1),
        .in_eth_data(10),
        .in_eth_empty(10),
        .in_eth_valid(1),
        .in_emptylist_out_data(20),
        .in_emptylist_out_valid(0)
    );
    @(negedge clk);
    // Set all inputs to a random value to make sure that they are not influencing the output without a clock
    SetInputs (
        .in_eth_sop($urandom_range(0,1)),
        .in_eth_eop($urandom_range(0,1)),
        .in_eth_data($urandom_range(0,1000)),
        .in_eth_empty($urandom_range(0,1000)),
        .in_eth_valid($urandom_range(0,1)),
        .in_emptylist_out_data($urandom_range(0,100)),
        .in_emptylist_out_valid($urandom_range(0,1))
    );
    #1;
    ValidateTest(
        .out_pkt_buffer_address(15'h03aa),
        .out_pkt_buffer_write(0),
        .pkt_buffer_writedata_sop(previous_pkt_buffer_writedata.sop),
        .pkt_buffer_writedata_eop(previous_pkt_buffer_writedata.eop),
        .pkt_buffer_writedata_empty(previous_pkt_buffer_writedata.empty),
        .pkt_buffer_writedata_data(previous_pkt_buffer_writedata.data),
        .out_pkt_sop(0),
        .out_pkt_eop(0),
        .out_pkt_valid(0),
        .out_pkt_data(10),
        .out_meta_valid(0),
        .meta_data_pktID(0),
        .meta_data_flits(0)
    );

    SetInputs (
        .in_eth_sop(1),
        .in_eth_eop(1),
        .in_eth_data(10),
        .in_eth_empty(10),
        .in_eth_valid(1),
        .in_emptylist_out_data(20),
        .in_emptylist_out_valid(0)
    );
    @(negedge clk);
    // Set all inputs to a random value to make sure that they are not influencing the output without a clock
    SetInputs (
        .in_eth_sop($urandom_range(0,1)),
        .in_eth_eop($urandom_range(0,1)),
        .in_eth_data($urandom_range(0,1000)),
        .in_eth_empty($urandom_range(0,1000)),
        .in_eth_valid($urandom_range(0,1)),
        .in_emptylist_out_data($urandom_range(0,100)),
        .in_emptylist_out_valid($urandom_range(0,1))
    );
    #1;
    ValidateTest(
        .out_pkt_buffer_address(15'h03aa),
        .out_pkt_buffer_write(0),
        .pkt_buffer_writedata_sop(1),
        .pkt_buffer_writedata_eop(1),
        .pkt_buffer_writedata_empty(10),
        .pkt_buffer_writedata_data(10),
        .out_pkt_sop(0),
        .out_pkt_eop(0),
        .out_pkt_valid(0),
        .out_pkt_data(10),
        .out_meta_valid(0),
        .meta_data_pktID(0),
        .meta_data_flits(0)
    );

    // Set eth_sop to 0 to test if pkt_sop, eop, valid and meta_data.pktID, flits and meta_valid stays at 0
    SetInputs (
        .in_eth_sop(0),
        .in_eth_eop(1),
        .in_eth_data(10),
        .in_eth_empty(10),
        .in_eth_valid(1),
        .in_emptylist_out_data(20),
        .in_emptylist_out_valid($urandom_range(0,1))
    );
    @(negedge clk);
    // Set all inputs to a random value to make sure that they are not influencing the output without a clock
    SetInputs (
        .in_eth_sop($urandom_range(0,1)),
        .in_eth_eop($urandom_range(0,1)),
        .in_eth_data($urandom_range(0,1000)),
        .in_eth_empty($urandom_range(0,1000)),
        .in_eth_valid($urandom_range(0,1)),
        .in_emptylist_out_data($urandom_range(0,100)),
        .in_emptylist_out_valid($urandom_range(0,1))
    );
    #1;
    ValidateTest(
        .out_pkt_buffer_address(15'h03aa),
        .out_pkt_buffer_write(0),
        .pkt_buffer_writedata_sop(1),
        .pkt_buffer_writedata_eop(1),
        .pkt_buffer_writedata_empty(10),
        .pkt_buffer_writedata_data(10),
        .out_pkt_sop(0),
        .out_pkt_eop(0),
        .out_pkt_valid(0),
        .out_pkt_data(10),
        .out_meta_valid(0),
        .meta_data_pktID(0),
        .meta_data_flits(0)
    );

    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

endtask

initial begin
    clk = 0;
    rst = 0;
    $display("---------------------");
    $display("Reset test");
    flits = 0;
    // Set all inputs to 0
    SetInputs (
        .in_eth_sop(0),
        .in_eth_eop(0),
        .in_eth_data(0),
        .in_eth_empty(0),
        .in_eth_valid(0),
        .in_emptylist_out_data(0),
        .in_emptylist_out_valid(0)
    );

    @(negedge clk);
    rst = 1;
    @(negedge clk);
    rst = 0;
    @(negedge clk);
    test_result = 0;
    ValidateTest(
        .out_pkt_buffer_address(15'hx), // No value set. X is expected.
        .out_pkt_buffer_write(0),
        .pkt_buffer_writedata_sop(0),
        .pkt_buffer_writedata_eop(0),
        .pkt_buffer_writedata_empty(0),
        .pkt_buffer_writedata_data(0),
        .out_pkt_sop(0),
        .out_pkt_eop(0),
        .out_pkt_valid(0),
        .out_pkt_data(512'hx), // No value set. X is expected.
        .out_meta_valid(0),
        .meta_data_pktID(0),
        .meta_data_flits(0)
    );
    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    last_pkt_buffer_address = 15'hx;

    $display("---------------------");
    $display("Main test");
    MainTest();

    $display("---------------------");
    $display("Second reset test");
    flits = 0;
    test_result = 0;
    // Set all inputs to 0
    SetInputs (
        .in_eth_sop(0),
        .in_eth_eop(0),
        .in_eth_data(0),
        .in_eth_empty(0),
        .in_eth_valid(0),
        .in_emptylist_out_data(0),
        .in_emptylist_out_valid(0)
    );

    @(negedge clk);
    rst = 1;
    @(negedge clk);
    rst = 0;
    ValidateTest(
        .out_pkt_buffer_address(15'h03ab),
        .out_pkt_buffer_write(0),
        .pkt_buffer_writedata_sop(0), // last value
        .pkt_buffer_writedata_eop(1), // last value
        .pkt_buffer_writedata_empty(10), // last value
        .pkt_buffer_writedata_data(10), // last value
        .out_pkt_sop(0),
        .out_pkt_eop(0),
        .out_pkt_valid(0),
        .out_pkt_data(10), // last value
        .out_meta_valid(0),
        .meta_data_pktID(0),
        .meta_data_flits(0)
    );
    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    last_pkt_buffer_address = 15'h03ab;

    $display("---------------------");
    $display("Rerun main test");
    MainTest();
    $display("---------------------");
    
    @(negedge clk);



    $finish();
end

endmodule