module tb;

// Interface signals
logic        clk;
logic        rst;
metadata_t   in_meta_data;
logic        in_meta_valid;
logic        in_meta_ready;
metadata_t   out_meta_data;
logic        out_meta_valid;
logic        out_meta_ready;
logic [31:0] nb_fallback_queues;
logic        enable_rr;

flow_director uu_flow_director(
    .clk               (clk               ),
    .rst               (rst               ),
    .in_meta_data      (in_meta_data      ),
    .in_meta_valid     (in_meta_valid     ),
    .in_meta_ready     (in_meta_ready     ),
    .out_meta_data     (out_meta_data     ),
    .out_meta_valid    (out_meta_valid    ),
    .out_meta_ready    (out_meta_ready    ),
    .nb_fallback_queues(nb_fallback_queues),
    .enable_rr         (enable_rr         )
);

// TB signals
bool test_result;
logic [31:0] rr_queue;

initial begin
    $dumpfile("test.vcd");
    $dumpvars(0,tb);
end

always #5 clk = ~clk;

task SetInputs (logic [7:0]               prot,      logic [31:0] sIP,          logic [31:0]           dIP,            logic [15:0] sPort,
                logic [15:0]              dPort,     logic [15:0] len,          logic [PKT_AWIDTH-1:0] pktID,          logic [4:0]  flits,
                logic [8:0]               tcp_flags, logic [2:0]  pkt_flags,    logic [31:0]           pkt_queue_id,   logic [31:0] hash,
                logic [PADDING_WIDTH-1:0] padding,   logic        o_meta_ready, logic [31:0]           nb_fallback_qs, logic        en_rr,
                logic                     i_meta_valid);

    in_meta_data.prot         = prot;
    in_meta_data.tuple.sIP    = sIP;
    in_meta_data.tuple.dIP    = dIP;
    in_meta_data.tuple.sPort  = sPort;
    in_meta_data.tuple.dPort  = dPort;
    in_meta_data.len          = len;
    in_meta_data.pktID        = pktID;
    in_meta_data.flits        = flits;
    in_meta_data.tcp_flags    = tcp_flags;
    in_meta_data.pkt_flags    = pkt_flags;
    in_meta_data.pkt_queue_id = pkt_queue_id;
    in_meta_data.hash         = hash;
    in_meta_data.padding      = padding;
    in_meta_valid             = i_meta_valid;
    out_meta_ready            = o_meta_ready;
    nb_fallback_queues        = nb_fallback_qs;
    enable_rr                 = en_rr;

endtask

task ValidateTest(logic [7:0]               prot,      logic [31:0] sIP,          logic [31:0]           dIP,            logic [15:0] sPort,
                  logic [15:0]              dPort,     logic [15:0] len,          logic [PKT_AWIDTH-1:0] pktID,          logic [4:0]  flits,
                  logic [8:0]               tcp_flags, logic [2:0]  pkt_flags,    logic [31:0]           pkt_queue_id,   logic [31:0] hash,
                  logic [PADDING_WIDTH-1:0] padding,   logic        o_meta_ready, logic                  i_meta_valid);

    test_result = 1;

    if(out_meta_data.pkt_flags != pkt_flags) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.pkt_flags was %d, received %d", pkt_flags, out_meta_data.pkt_flags);
    end

    
    if(in_meta_ready != o_meta_ready) begin
        test_result = 0;
        $error("FAIL! Expected in_meta_ready was %d, received %d", o_meta_ready, in_meta_ready);
    end

    if(out_meta_valid != i_meta_valid) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_valid was %d, received %d", i_meta_valid, out_meta_valid);
    end

    if(out_meta_data.prot != prot) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.prot was %d, received %d", prot, out_meta_data.prot);
    end

    if(out_meta_data.tuple.sIP != sIP) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.tuple.sIP was %d, received %d", sIP, out_meta_data.tuple.sIP);
    end

    if(out_meta_data.tuple.dIP != dIP) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.tuple.dIP was %d, received %d", dIP, out_meta_data.tuple.dIP);
    end

    if(out_meta_data.tuple.sPort != sPort) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.tuple.sPort was %d, received %d", sPort, out_meta_data.tuple.sPort);
    end

    if(out_meta_data.tuple.dPort != dPort) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.tuple.dPort was %d, received %d", dPort, out_meta_data.tuple.dPort);
    end

    if(out_meta_data.len != len) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.len was %d, received %d", len, out_meta_data.len);
    end

    if(out_meta_data.pktID != pktID) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.pktID was %d, received %d", pktID, out_meta_data.pktID);
    end

    if(out_meta_data.flits != flits) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.flits was %d, received %d", flits, out_meta_data.flits);
    end

    if(out_meta_data.tcp_flags != tcp_flags) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.tcp_flags was %d, received %d", tcp_flags, out_meta_data.tcp_flags);
    end

    if(out_meta_data.pkt_queue_id != pkt_queue_id) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.pkt_queue_id was %d, received %d", pkt_queue_id, out_meta_data.pkt_queue_id);
    end

    if(out_meta_data.hash != hash) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.hash was %d, received %d", hash, out_meta_data.hash);
    end

    if(out_meta_data.padding != padding) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.padding was %d, received %d", padding, out_meta_data.padding);
    end

    if(test_result) begin
        $display("PASS!");
    end

endtask

task TestWithoutRR();
    @(negedge clk);

    $display("  a- Test with pkt_queue_id different than '1");
    // Test with pkt_queue_id != '1
    SetInputs (.prot ($urandom_range(0,2**8-1)),     .sIP($urandom_range(0,2**32-1)),      .dIP  ($urandom_range(0,2**32-1)),          .sPort($urandom_range(0,2**16-1)),
               .dPort($urandom_range(0,2**16-1)),    .len($urandom_range(0,2**16-1)),      .pktID($urandom_range(0,2**10-1)),          .flits($urandom_range(0,2**5-1)),
               .tcp_flags($urandom_range(0,2**9-1)), .pkt_flags($urandom_range(0,2**3-1)), .pkt_queue_id($urandom_range(0,2**32-2)),   .hash($urandom_range(0,2**32-1)),
               .padding($urandom_range(0,2**45-1)),  .o_meta_ready($urandom_range(0,1)),   .nb_fallback_qs($urandom_range(0,2**32-1)), .en_rr(0),
               .i_meta_valid($urandom_range(0,1)));
    
    @(negedge clk);

    // Output pkt_flags must be equal to PKT_PCIE
    // All other outputs must be equal to its respective input
    ValidateTest(.prot(in_meta_data.prot),           .sIP(in_meta_data.tuple.sIP),  .dIP(in_meta_data.tuple.dIP),             .sPort(in_meta_data.tuple.sPort),
                 .dPort(in_meta_data.tuple.dPort),   .len(in_meta_data.len),        .pktID(in_meta_data.pktID),               .flits(in_meta_data.flits),
                 .tcp_flags(in_meta_data.tcp_flags), .pkt_flags(PKT_PCIE),          .pkt_queue_id(in_meta_data.pkt_queue_id), .hash(in_meta_data.hash),
                 .padding(in_meta_data.padding),     .o_meta_ready(out_meta_ready), .i_meta_valid(in_meta_valid));
    
    $display("  b- Test with pkt_queue_id equal to '1. nb_fallback_queues different than 0");
    // Test with pkt_queue_id == '1 and nb_fallback_queues != 0
    SetInputs (.prot ($urandom_range(0,2**8-1)),     .sIP($urandom_range(0,2**32-1)),      .dIP  ($urandom_range(0,2**32-1)),          .sPort($urandom_range(0,2**16-1)),
               .dPort($urandom_range(0,2**16-1)),    .len($urandom_range(0,2**16-1)),      .pktID($urandom_range(0,2**10-1)),          .flits($urandom_range(0,2**5-1)),
               .tcp_flags($urandom_range(0,2**9-1)), .pkt_flags($urandom_range(0,2**3-1)), .pkt_queue_id('1),                          .hash($urandom_range(0,2**32-1)),
               .padding($urandom_range(0,2**45-1)),  .o_meta_ready($urandom_range(0,1)),   .nb_fallback_qs($urandom_range(1,2**32-1)), .en_rr(0),
               .i_meta_valid($urandom_range(0,1)));

    @(negedge clk);
    // With nb_fallback_queues != 0, pkt_flags must be equal to PKT_PCIE and pkt_queue_id must be a bit by bit "AND" of hash and (nb_fallback_queues - 1)
    // All other outputs must be equal to its respective input
    ValidateTest(.prot(in_meta_data.prot),           .sIP(in_meta_data.tuple.sIP),  .dIP(in_meta_data.tuple.dIP),                              .sPort(in_meta_data.tuple.sPort),
                 .dPort(in_meta_data.tuple.dPort),   .len(in_meta_data.len),        .pktID(in_meta_data.pktID),                                .flits(in_meta_data.flits),
                 .tcp_flags(in_meta_data.tcp_flags), .pkt_flags(PKT_PCIE),          .pkt_queue_id(in_meta_data.hash & (nb_fallback_queues-1)), .hash(in_meta_data.hash),
                 .padding(in_meta_data.padding),     .o_meta_ready(out_meta_ready), .i_meta_valid(in_meta_valid));
    
    $display("  c- Test with pkt_queue_id equal to '1. nb_fallback_queues equal to 0");
    // Test with pkt_queue_id == '1 and nb_fallback_queues == 0
    SetInputs (.prot ($urandom_range(0,2**8-1)),     .sIP($urandom_range(0,2**32-1)),      .dIP  ($urandom_range(0,2**32-1)), .sPort($urandom_range(0,2**16-1)),
               .dPort($urandom_range(0,2**16-1)),    .len($urandom_range(0,2**16-1)),      .pktID($urandom_range(0,2**10-1)), .flits($urandom_range(0,2**5-1)),
               .tcp_flags($urandom_range(0,2**9-1)), .pkt_flags($urandom_range(0,2**3-1)), .pkt_queue_id('1),                 .hash($urandom_range(0,2**32-1)),
               .padding($urandom_range(0,2**45-1)),  .o_meta_ready($urandom_range(0,1)),   .nb_fallback_qs(0),                .en_rr(0),
               .i_meta_valid($urandom_range(0,1)));
    
    @(negedge clk);
    // With nb_fallback_queues == 0, pkt_flags must be equal to PKT_DROP
    // All other outputs must be equal to its respective input
    ValidateTest(.prot(in_meta_data.prot),           .sIP(in_meta_data.tuple.sIP),  .dIP(in_meta_data.tuple.dIP),             .sPort(in_meta_data.tuple.sPort),
                 .dPort(in_meta_data.tuple.dPort),   .len(in_meta_data.len),        .pktID(in_meta_data.pktID),               .flits(in_meta_data.flits),
                 .tcp_flags(in_meta_data.tcp_flags), .pkt_flags(PKT_DROP),          .pkt_queue_id(in_meta_data.pkt_queue_id), .hash(in_meta_data.hash),
                 .padding(in_meta_data.padding),     .o_meta_ready(out_meta_ready), .i_meta_valid(in_meta_valid));
    
    @(negedge clk);

endtask

task TestWithRR();
    @(negedge clk);

    $display("  a- Test with pkt_queue_id different than '1");
    // Test with pkt_queue_id != '1
    SetInputs (.prot ($urandom_range(0,2**8-1)),     .sIP($urandom_range(0,2**32-1)),      .dIP  ($urandom_range(0,2**32-1)),          .sPort($urandom_range(0,2**16-1)),
               .dPort($urandom_range(0,2**16-1)),    .len($urandom_range(0,2**16-1)),      .pktID($urandom_range(0,2**10-1)),          .flits($urandom_range(0,2**5-1)),
               .tcp_flags($urandom_range(0,2**9-1)), .pkt_flags($urandom_range(0,2**3-1)), .pkt_queue_id($urandom_range(0,2**32-2)),   .hash($urandom_range(0,2**32-1)),
               .padding($urandom_range(0,2**45-1)),  .o_meta_ready($urandom_range(0,1)),   .nb_fallback_qs($urandom_range(0,2**32-1)), .en_rr(1),
               .i_meta_valid($urandom_range(0,1)));
    
    @(negedge clk);

    // Output pkt_flags must be equal to PKT_PCIE
    // All other outputs must be equal to its respective input
    ValidateTest(.prot(in_meta_data.prot),           .sIP(in_meta_data.tuple.sIP),  .dIP(in_meta_data.tuple.dIP),             .sPort(in_meta_data.tuple.sPort),
                 .dPort(in_meta_data.tuple.dPort),   .len(in_meta_data.len),        .pktID(in_meta_data.pktID),               .flits(in_meta_data.flits),
                 .tcp_flags(in_meta_data.tcp_flags), .pkt_flags(PKT_PCIE),          .pkt_queue_id(in_meta_data.pkt_queue_id), .hash(in_meta_data.hash),
                 .padding(in_meta_data.padding),     .o_meta_ready(out_meta_ready), .i_meta_valid(in_meta_valid));

    $display("  b- Test with pkt_queue_id equal to '1. nb_fallback_queues different than 0");
    // Test with pkt_queue_id == '1 and nb_fallback_queues != 0
    SetInputs (.prot ($urandom_range(0,2**8-1)),     .sIP($urandom_range(0,2**32-1)),      .dIP  ($urandom_range(0,2**32-1)),          .sPort($urandom_range(0,2**16-1)),
               .dPort($urandom_range(0,2**16-1)),    .len($urandom_range(0,2**16-1)),      .pktID($urandom_range(0,2**10-1)),          .flits($urandom_range(0,2**5-1)),
               .tcp_flags($urandom_range(0,2**9-1)), .pkt_flags($urandom_range(0,2**3-1)), .pkt_queue_id('1),                          .hash($urandom_range(0,2**32-1)),
               .padding($urandom_range(0,2**45-1)),  .o_meta_ready($urandom_range(0,1)),   .nb_fallback_qs($urandom_range(1,2**32-1)), .en_rr(1),
               .i_meta_valid($urandom_range(0,1)));

    @(negedge clk);
    // Reset so the Round Robin queue resets to 0.
    rst = 1;
    @(negedge clk);
    rst = 0;
    rr_queue = 0;
    // With nb_fallback_queues != 0, pkt_flags must be equal to PKT_PCIE and pkt_queue_id must be the Round Robin queue internal register.
    // The Round Robin queue value must be reset at 0, and be equal to an AND operation of itself + 1 and nb_fallback_queues - 1 every cycle that enable_rr is asserted.
    // All other outputs must be equal to its respective input
    for(int i = 0; i < 5; i++) begin
        ValidateTest(.prot(in_meta_data.prot),           .sIP(in_meta_data.tuple.sIP),  .dIP(in_meta_data.tuple.dIP), .sPort(in_meta_data.tuple.sPort),
                    .dPort(in_meta_data.tuple.dPort),   .len(in_meta_data.len),        .pktID(in_meta_data.pktID),    .flits(in_meta_data.flits),
                    .tcp_flags(in_meta_data.tcp_flags), .pkt_flags(PKT_PCIE),          .pkt_queue_id(rr_queue),       .hash(in_meta_data.hash),
                    .padding(in_meta_data.padding),     .o_meta_ready(out_meta_ready), .i_meta_valid(in_meta_valid));
        SetInputs (.prot ($urandom_range(0,2**8-1)),     .sIP($urandom_range(0,2**32-1)),      .dIP  ($urandom_range(0,2**32-1)),          .sPort($urandom_range(0,2**16-1)),
                   .dPort($urandom_range(0,2**16-1)),    .len($urandom_range(0,2**16-1)),      .pktID($urandom_range(0,2**10-1)),          .flits($urandom_range(0,2**5-1)),
                   .tcp_flags($urandom_range(0,2**9-1)), .pkt_flags($urandom_range(0,2**3-1)), .pkt_queue_id('1),                          .hash($urandom_range(0,2**32-1)),
                   .padding($urandom_range(0,2**45-1)),  .o_meta_ready($urandom_range(0,1)),   .nb_fallback_qs($urandom_range(1,2**32-1)), .en_rr(1),
                   .i_meta_valid($urandom_range(0,1)));
        rr_queue = (rr_queue + 1) & (nb_fallback_queues - 1);
        @(negedge clk);
    end
    
    $display("  c- Test with pkt_queue_id equal to '1. nb_fallback_queues equal to 0");
    // Test with pkt_queue_id == '1 and nb_fallback_queues == 0
    SetInputs (.prot ($urandom_range(0,2**8-1)),     .sIP($urandom_range(0,2**32-1)),      .dIP  ($urandom_range(0,2**32-1)), .sPort($urandom_range(0,2**16-1)),
               .dPort($urandom_range(0,2**16-1)),    .len($urandom_range(0,2**16-1)),      .pktID($urandom_range(0,2**10-1)), .flits($urandom_range(0,2**5-1)),
               .tcp_flags($urandom_range(0,2**9-1)), .pkt_flags($urandom_range(0,2**3-1)), .pkt_queue_id('1),                 .hash($urandom_range(0,2**32-1)),
               .padding($urandom_range(0,2**45-1)),  .o_meta_ready($urandom_range(0,1)),   .nb_fallback_qs(0),                .en_rr(1),
               .i_meta_valid($urandom_range(0,1)));
    
    @(negedge clk);
    // With nb_fallback_queues == 0, pkt_flags must be equal to PKT_DROP
    // All other outputs must be equal to its respective input
    ValidateTest(.prot(in_meta_data.prot),           .sIP(in_meta_data.tuple.sIP),  .dIP(in_meta_data.tuple.dIP),             .sPort(in_meta_data.tuple.sPort),
                 .dPort(in_meta_data.tuple.dPort),   .len(in_meta_data.len),        .pktID(in_meta_data.pktID),               .flits(in_meta_data.flits),
                 .tcp_flags(in_meta_data.tcp_flags), .pkt_flags(PKT_DROP),          .pkt_queue_id(in_meta_data.pkt_queue_id), .hash(in_meta_data.hash),
                 .padding(in_meta_data.padding),     .o_meta_ready(out_meta_ready), .i_meta_valid(in_meta_valid));
    
    @(negedge clk);

endtask

initial begin
    clk = 0;
    rst = 0;
    // Set all inputs to 0
    SetInputs (.prot (0),     .sIP(0),          .dIP  (0),          .sPort(0),
               .dPort(0),     .len(0),          .pktID(0),          .flits(0),
               .tcp_flags(0), .pkt_flags(0),    .pkt_queue_id(0),   .hash(0),
               .padding(0),   .o_meta_ready(0), .nb_fallback_qs(0), .en_rr(0),
               .i_meta_valid(0));

    @(negedge clk);
    rst = 1;
    @(negedge clk);
    rst = 0;
    @(negedge clk);

    
    $display("\n--- Flow Director ---\n");
    $display("1- Test without round robin:");
    TestWithoutRR();
    $display("\n2- Test with round robin:");
    TestWithRR();
                
    @(negedge clk);

    $finish();
end

endmodule
