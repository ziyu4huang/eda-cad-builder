module tb;

// Interface signals
logic         clk;
logic         rst;
logic         disable_pcie;
logic [511:0] in_pkt_data;
logic         in_pkt_valid;
logic         in_pkt_ready;
logic         in_pkt_sop;
logic         in_pkt_eop;
logic [5:0]   in_pkt_empty;
logic [511:0] out_pkt_data;
logic         out_pkt_valid;
logic         out_pkt_ready;
logic         out_pkt_sop;
logic         out_pkt_eop;
logic [5:0]   out_pkt_empty;
metadata_t    in_meta_data;
logic         in_meta_valid;
logic         in_meta_ready;
metadata_t    out_meta_data;
logic         out_meta_valid;
logic         out_meta_ready;

parser uu_parser(
    .clk           (clk           ),
    .rst           (rst           ),
    .disable_pcie  (disable_pcie  ),
    .in_pkt_data   (in_pkt_data   ),
    .in_pkt_valid  (in_pkt_valid  ),
    .in_pkt_ready  (in_pkt_ready  ),
    .in_pkt_sop    (in_pkt_sop    ),
    .in_pkt_eop    (in_pkt_eop    ),
    .in_pkt_empty  (in_pkt_empty  ),
    .out_pkt_data  (out_pkt_data  ),
    .out_pkt_valid (out_pkt_valid ),
    .out_pkt_ready (out_pkt_ready ),
    .out_pkt_sop   (out_pkt_sop   ),
    .out_pkt_eop   (out_pkt_eop   ),
    .out_pkt_empty (out_pkt_empty ),
    .in_meta_data  (in_meta_data  ),
    .in_meta_valid (in_meta_valid ),
    .in_meta_ready (in_meta_ready ),
    .out_meta_data (out_meta_data ),
    .out_meta_valid(out_meta_valid),
    .out_meta_ready(out_meta_ready)
);

// TB signals
bool test_result;
logic [183:0] pkt_data_pt1;
logic [319:0] pkt_data_pt2;
logic [7:0] nx_ip_prot;
metadata_t metadata;

initial begin
    $dumpfile("test.vcd");
    $dumpvars(0,tb);
end

always #5 clk = ~clk;

task SetInputs (logic [7:0]               prot,      logic [31:0] sIP,          logic [31:0]           dIP,            logic [15:0] sPort,
                logic [15:0]              dPort,     logic [15:0] len,          logic [PKT_AWIDTH-1:0] pktID,          logic [4:0]  flits,
                logic [8:0]               tcp_flags, logic [2:0]  pkt_flags,    logic [31:0]           pkt_queue_id,
                logic [PADDING_WIDTH-1:0] padding,   logic        o_meta_ready, logic                  i_meta_valid,   logic        dis_pcie,
                logic [511:0]             pkt_data,  logic        pkt_valid,    logic                  pkt_sop,        logic        pkt_eop,
                logic [5:0]               pkt_empty, logic        pkt_ready);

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
    in_meta_data.padding      = padding;
    in_meta_valid             = i_meta_valid;
    out_meta_ready            = o_meta_ready;
    disable_pcie              = dis_pcie;
    in_pkt_data               = pkt_data;
    in_pkt_valid              = pkt_valid;
    in_pkt_sop                = pkt_sop;
    in_pkt_eop                = pkt_eop;
    in_pkt_empty              = pkt_empty;
    out_pkt_ready             = pkt_ready;
    

endtask

task ValidateTest(logic [7:0]               prot,      logic [31:0] sIP,          logic [31:0]           dIP,          logic [15:0] sPort,
                  logic [15:0]              dPort,     logic [15:0] len,          logic [PKT_AWIDTH-1:0] pktID,        logic [4:0]  flits,
                  logic [8:0]               tcp_flags, logic [2:0]  pkt_flags,    logic [31:0]           pkt_queue_id, logic [15:0] tcp_window,
                  logic [PADDING_WIDTH-1:0] padding,   logic        i_meta_valid, logic [15:0]           tcp_checksum, logic [15:0] tcp_urg_pointer);

    test_result = 1;

    if(in_pkt_ready != out_meta_ready) begin
        test_result = 0;
        $error("FAIL! Expected in_pkt_ready was %d, received %d", out_meta_ready, in_pkt_ready);
    end

    if(in_meta_ready != out_meta_ready) begin
        test_result = 0;
        $error("FAIL! Expected in_meta_ready was %d, received %d", out_meta_ready, in_meta_ready);
    end

    if(out_pkt_valid != 0) begin
        test_result = 0;
        $error("FAIL! Expected out_pkt_valid was %d, received %d", 0, out_pkt_valid);
    end

    if(out_meta_data.pkt_flags != pkt_flags) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.pkt_flags was %d, received %d", pkt_flags, out_meta_data.pkt_flags);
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

    if(out_meta_data.padding != padding) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.padding was %d, received %d", padding, out_meta_data.padding);
    end

    if(out_meta_data.tcp_window != tcp_window) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.tcp_window was %d, received %d", tcp_window, out_meta_data.tcp_window);
    end

    if(out_meta_data.tcp_checksum != tcp_checksum) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.tcp_checksum was %d, received %d", tcp_checksum, out_meta_data.tcp_checksum);
    end

    if(out_meta_data.tcp_urg_pointer != tcp_urg_pointer) begin
        test_result = 0;
        $error("FAIL! Expected out_meta_data.tcp_urg_pointer was %d, received %d", tcp_urg_pointer, out_meta_data.tcp_urg_pointer);
    end

    if(test_result) begin
        $display("PASS!");
    end

endtask

task MainTest();
    @(negedge clk);
    // in_pkt_empty, out_pkt_ready, in_meta_data (prot, sIP, dIP, sPort, dPort, len, tcp_flags, pkt_flags, pkt_queue_id and padding) are not used, so they are set to 0.
    // The only part of pkt_data that is a condition are bits 327 to 320. The rest can be random
    pkt_data_pt1 = {$urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**24-1)};
    pkt_data_pt2 = {$urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1),
                    $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1)};
    
    $display(" a- Test with ip_prot = PROT_TCP, disable_pcie = 1 and all control signals enabled so out_meta_data is updated.");
    // Set pkt_data ip_prot (bits 327 to 320) to PROT_TCP.
    // Set all control signas: out_meta_ready, in_meta_valid, pkt_valid, pkt_sop and pkt_eop to 1, so out_meta_data is updated.
    // Set disable_pcie to 1
    // All others are random or 0 (if unused)
    SetInputs (.prot (0),        .sIP(0),                         .dIP(0),                                    .sPort(0),
               .dPort(0),        .len(0),                         .pktID($urandom_range(0, 2**PKT_AWIDTH-1)), .flits($urandom_range(0, 2**5-1)),
               .tcp_flags(0),    .pkt_flags(0),                   .pkt_queue_id(0),
               .padding(0),      .o_meta_ready(1),                .i_meta_valid(1),                           .dis_pcie(1),
               .pkt_data({pkt_data_pt1, PROT_TCP, pkt_data_pt2}), .pkt_valid(1), .pkt_sop(1),                 .pkt_eop(1),
               .pkt_empty(0),    .pkt_ready(0));
            
    @(negedge clk);

    // Since out_meta_ready, in_meta_valid, pkt_valid, pkt_sop and pkt_eop are set to 1, out_meta_data is updated.
    ValidateTest(.prot(PROT_TCP), .sIP(in_pkt_data[128*2+47:128*2+16]), .dIP({in_pkt_data[128*2+15:128*2+0], in_pkt_data[128+127:128+112]}), .sPort(in_pkt_data[128+111:128+96]),
                 .dPort(in_pkt_data[128+95:128+80]), .len(in_pkt_data[128*2+127:128*2+112] - (in_pkt_data[128*3+11:128*3+8] << 2) - (in_pkt_data[128+15:128+12] << 2)),
                 .pktID(in_meta_data.pktID), .flits(in_meta_data.flits), .pkt_flags(PKT_ETH), .pkt_queue_id(0), .padding(0),   .i_meta_valid(1),
                 .tcp_flags({in_pkt_data[128+8], in_pkt_data[128+7], in_pkt_data[128+6], in_pkt_data[128+5], in_pkt_data[128+4], in_pkt_data[128+3], in_pkt_data[128+2], in_pkt_data[128+1], in_pkt_data[128+0]}),
                 .tcp_window(in_pkt_data[127:112]), .tcp_checksum(in_pkt_data[111:96]), .tcp_urg_pointer(in_pkt_data[95:80]));
    

    $display("   a.1- Test with ip_prot = PROT_TCP, disable_pcie = 0 and all control signals enabled so out_meta_data is updated.");

    for(int i = 0; i < 10; i++) begin
        pkt_data_pt1 = {$urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**24-1)};
        pkt_data_pt2 = {$urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1),
                        $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1)};

        // Set pkt_data ip_prot (bits 327 to 320) to PROT_TCP.
        // Set all control signas: out_meta_ready, in_meta_valid, pkt_valid, pkt_sop and pkt_eop to 1, so out_meta_data is updated.
        // Set disable_pcie to 0
        // All others are random or 0 (if unused)
        SetInputs (.prot (0),        .sIP(0),                         .dIP(0),                                    .sPort(0),
                   .dPort(0),        .len(0),                         .pktID($urandom_range(0, 2**PKT_AWIDTH-1)), .flits($urandom_range(0, 2**5-1)),
                   .tcp_flags(0),    .pkt_flags(0),                   .pkt_queue_id(0),
                   .padding(0),      .o_meta_ready(1),                .i_meta_valid(1),                           .dis_pcie(0),
                   .pkt_data({pkt_data_pt1, PROT_TCP, pkt_data_pt2}), .pkt_valid(1), .pkt_sop(1),                 .pkt_eop(1),
                   .pkt_empty(0),    .pkt_ready(0));
                
        @(negedge clk);

        // Since out_meta_ready, in_meta_valid, pkt_valid, pkt_sop and pkt_eop are set to 1, out_meta_data is updated.
        // if tcp_syn (in_pkt_data[129]) is asserted, both sIP and sPort (in PROT_TCP) should be 0
        if(in_pkt_data[129]) begin
            ValidateTest(.prot(PROT_TCP), .sIP(0), .dIP({in_pkt_data[128*2+15:128*2+0], in_pkt_data[128+127:128+112]}), .sPort(0),
                         .dPort(in_pkt_data[128+95:128+80]), .len(in_pkt_data[128*2+127:128*2+112] - (in_pkt_data[128*3+11:128*3+8] << 2) - (in_pkt_data[128+15:128+12] << 2)),
                         .pktID(in_meta_data.pktID), .flits(in_meta_data.flits), .pkt_flags(PKT_PCIE), .pkt_queue_id(0), .padding(0),   .i_meta_valid(1),
                         .tcp_flags({in_pkt_data[128+8], in_pkt_data[128+7], in_pkt_data[128+6], in_pkt_data[128+5], in_pkt_data[128+4], in_pkt_data[128+3], in_pkt_data[128+2], in_pkt_data[128+1], in_pkt_data[128+0]}),
                         .tcp_window(in_pkt_data[127:112]), .tcp_checksum(in_pkt_data[111:96]), .tcp_urg_pointer(in_pkt_data[95:80]));
        end else begin
            ValidateTest(.prot(PROT_TCP), .sIP(in_pkt_data[128*2+47:128*2+16]), .dIP({in_pkt_data[128*2+15:128*2+0], in_pkt_data[128+127:128+112]}), .sPort(in_pkt_data[128+111:128+96]),
                         .dPort(in_pkt_data[128+95:128+80]), .len(in_pkt_data[128*2+127:128*2+112] - (in_pkt_data[128*3+11:128*3+8] << 2) - (in_pkt_data[128+15:128+12] << 2)),
                         .pktID(in_meta_data.pktID), .flits(in_meta_data.flits), .pkt_flags(PKT_PCIE), .pkt_queue_id(0), .padding(0),   .i_meta_valid(1),
                         .tcp_flags({in_pkt_data[128+8], in_pkt_data[128+7], in_pkt_data[128+6], in_pkt_data[128+5], in_pkt_data[128+4], in_pkt_data[128+3], in_pkt_data[128+2], in_pkt_data[128+1], in_pkt_data[128+0]}),
                         .tcp_window(in_pkt_data[127:112]), .tcp_checksum(in_pkt_data[111:96]), .tcp_urg_pointer(in_pkt_data[95:80]));
        end
    end
    
    metadata = out_meta_data;

    $display(" b- Test with fully random data and one control signal set to zero at a time so out_meta_data is not updated.");
    $display("   b.1- out_meta_ready set to 0 and all others at 1");
    SetInputs (.prot (0),        .sIP(0),             .dIP(0),                                    .sPort(0),
               .dPort(0),        .len(0),             .pktID($urandom_range(0, 2**PKT_AWIDTH-1)), .flits($urandom_range(0, 2**5-1)),
               .tcp_flags(0),    .pkt_flags(0),       .pkt_queue_id(0),
               .padding(0),      .o_meta_ready(0),    .i_meta_valid(1),                           .dis_pcie(1),
               .pkt_data($urandom_range(0,2**512-1)), .pkt_valid(1), .pkt_sop(1),                 .pkt_eop(1),
               .pkt_empty(0),    .pkt_ready(0));
            
    @(negedge clk);

    // Since out_meta_ready is set to 0, out_meta_data is not updated.
    ValidateTest(.prot(metadata.prot), .sIP(metadata.tuple.sIP), .dIP(metadata.tuple.dIP), .sPort(metadata.tuple.sPort),
                 .dPort(metadata.tuple.dPort), .len(metadata.len), .pktID(metadata.pktID), .flits(metadata.flits),
                 .tcp_flags(metadata.tcp_flags), .pkt_flags(metadata.pkt_flags), .pkt_queue_id(metadata.pkt_queue_id),
                 .padding(metadata.padding),   .i_meta_valid(0),
                 .tcp_window(metadata.tcp_window), .tcp_checksum(metadata.tcp_checksum), .tcp_urg_pointer(metadata.tcp_urg_pointer));

    $display("   b.2- in_meta_valid set to 0 and all others at 1");
    SetInputs (.prot (0),        .sIP(0),             .dIP(0),                                    .sPort(0),
               .dPort(0),        .len(0),             .pktID($urandom_range(0, 2**PKT_AWIDTH-1)), .flits($urandom_range(0, 2**5-1)),
               .tcp_flags(0),    .pkt_flags(0),       .pkt_queue_id(0),
               .padding(0),      .o_meta_ready(1),    .i_meta_valid(0),                           .dis_pcie(1),
               .pkt_data($urandom_range(0,2**512-1)), .pkt_valid(1), .pkt_sop(1),                 .pkt_eop(1),
               .pkt_empty(0),    .pkt_ready(0));
            
    @(negedge clk);

    // Since in_meta_valid is set to 0, out_meta_data is not updated.
    ValidateTest(.prot(metadata.prot), .sIP(metadata.tuple.sIP), .dIP(metadata.tuple.dIP), .sPort(metadata.tuple.sPort),
                 .dPort(metadata.tuple.dPort), .len(metadata.len), .pktID(metadata.pktID), .flits(metadata.flits),
                 .tcp_flags(metadata.tcp_flags), .pkt_flags(metadata.pkt_flags), .pkt_queue_id(metadata.pkt_queue_id),
                 .padding(metadata.padding),   .i_meta_valid(0),
                 .tcp_window(metadata.tcp_window), .tcp_checksum(metadata.tcp_checksum), .tcp_urg_pointer(metadata.tcp_urg_pointer));
    
    $display("   b.3- in_pkt_valid set to 0 and all others at 1");
    SetInputs (.prot (0),        .sIP(0),             .dIP(0),                                    .sPort(0),
               .dPort(0),        .len(0),             .pktID($urandom_range(0, 2**PKT_AWIDTH-1)), .flits($urandom_range(0, 2**5-1)),
               .tcp_flags(0),    .pkt_flags(0),       .pkt_queue_id(0),
               .padding(0),      .o_meta_ready(1),    .i_meta_valid(1),                           .dis_pcie(1),
               .pkt_data($urandom_range(0,2**512-1)), .pkt_valid(0), .pkt_sop(1),                 .pkt_eop(1),
               .pkt_empty(0),    .pkt_ready(0));
            
    @(negedge clk);

    // Since in_pkt_valid is set to 0, out_meta_data is not updated.
    ValidateTest(.prot(metadata.prot), .sIP(metadata.tuple.sIP), .dIP(metadata.tuple.dIP), .sPort(metadata.tuple.sPort),
                 .dPort(metadata.tuple.dPort), .len(metadata.len), .pktID(metadata.pktID), .flits(metadata.flits),
                 .tcp_flags(metadata.tcp_flags), .pkt_flags(metadata.pkt_flags), .pkt_queue_id(metadata.pkt_queue_id),
                 .padding(metadata.padding),   .i_meta_valid(0),
                 .tcp_window(metadata.tcp_window), .tcp_checksum(metadata.tcp_checksum), .tcp_urg_pointer(metadata.tcp_urg_pointer));
    
    $display("   b.4- in_pkt_sop set to 0 and all others at 1");
    SetInputs (.prot (0),        .sIP(0),             .dIP(0),                                    .sPort(0),
               .dPort(0),        .len(0),             .pktID($urandom_range(0, 2**PKT_AWIDTH-1)), .flits($urandom_range(0, 2**5-1)),
               .tcp_flags(0),    .pkt_flags(0),       .pkt_queue_id(0),
               .padding(0),      .o_meta_ready(1),    .i_meta_valid(1),                           .dis_pcie(1),
               .pkt_data($urandom_range(0,2**512-1)), .pkt_valid(1), .pkt_sop(0),                 .pkt_eop(1),
               .pkt_empty(0),    .pkt_ready(0));
            
    @(negedge clk);

    // Since in_pkt_sop is set to 0, out_meta_data is not updated.
    ValidateTest(.prot(metadata.prot), .sIP(metadata.tuple.sIP), .dIP(metadata.tuple.dIP), .sPort(metadata.tuple.sPort),
                 .dPort(metadata.tuple.dPort), .len(metadata.len), .pktID(metadata.pktID), .flits(metadata.flits),
                 .tcp_flags(metadata.tcp_flags), .pkt_flags(metadata.pkt_flags), .pkt_queue_id(metadata.pkt_queue_id),
                 .padding(metadata.padding),   .i_meta_valid(0),
                 .tcp_window(metadata.tcp_window), .tcp_checksum(metadata.tcp_checksum), .tcp_urg_pointer(metadata.tcp_urg_pointer));

    $display("   b.5- in_pkt_eop set to 0 and all others at 1");
    SetInputs (.prot (0),        .sIP(0),             .dIP(0),                                    .sPort(0),
               .dPort(0),        .len(0),             .pktID($urandom_range(0, 2**PKT_AWIDTH-1)), .flits($urandom_range(0, 2**5-1)),
               .tcp_flags(0),    .pkt_flags(0),       .pkt_queue_id(0),
               .padding(0),      .o_meta_ready(1),    .i_meta_valid(1),                           .dis_pcie(1),
               .pkt_data($urandom_range(0,2**512-1)), .pkt_valid(1), .pkt_sop(1),                 .pkt_eop(0),
               .pkt_empty(0),    .pkt_ready(0));
            
    @(negedge clk);

    // Since in_pkt_eop is set to 0, out_meta_data is not updated.
    ValidateTest(.prot(metadata.prot), .sIP(metadata.tuple.sIP), .dIP(metadata.tuple.dIP), .sPort(metadata.tuple.sPort),
                 .dPort(metadata.tuple.dPort), .len(metadata.len), .pktID(metadata.pktID), .flits(metadata.flits),
                 .tcp_flags(metadata.tcp_flags), .pkt_flags(metadata.pkt_flags), .pkt_queue_id(metadata.pkt_queue_id),
                 .padding(metadata.padding),   .i_meta_valid(0),
                 .tcp_window(metadata.tcp_window), .tcp_checksum(metadata.tcp_checksum), .tcp_urg_pointer(metadata.tcp_urg_pointer));
    

    pkt_data_pt1 = {$urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**24-1)};
    pkt_data_pt2 = {$urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1),
                    $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1)};
    
    $display(" c- Test with ip_prot = PROT_UDP, disable_pcie = 1 and all control signals enabled so out_meta_data is updated.");
    // Set pkt_data ip_prot (bits 327 to 320) to PROT_UDP.
    // Set all control signas: out_meta_ready, in_meta_valid, pkt_valid, pkt_sop and pkt_eop to 1, so out_meta_data is updated.
    // Set disable_pcie to 1
    // All others are random or 0 (if unused)
    SetInputs (.prot (0),        .sIP(0),                         .dIP(0),                                    .sPort(0),
               .dPort(0),        .len(0),                         .pktID($urandom_range(0, 2**PKT_AWIDTH-1)), .flits($urandom_range(0, 2**5-1)),
               .tcp_flags(0),    .pkt_flags(0),                   .pkt_queue_id(0),
               .padding(0),      .o_meta_ready(1),                .i_meta_valid(1),                           .dis_pcie(1),
               .pkt_data({pkt_data_pt1, PROT_UDP, pkt_data_pt2}), .pkt_valid(1), .pkt_sop(1),                 .pkt_eop(1),
               .pkt_empty(0),    .pkt_ready(0));
            
    @(negedge clk);

    // Since out_meta_ready, in_meta_valid, pkt_valid, pkt_sop and pkt_eop are set to 1, out_meta_data is updated.
    ValidateTest(.prot(PROT_UDP), .sIP(0), .dIP({in_pkt_data[128*2+15:128*2+0], in_pkt_data[128+127:128+112]}), .sPort(0),
                 .dPort(in_pkt_data[128+95:128+80]), .len(in_pkt_data[128*2+127:128*2+112] - (in_pkt_data[128*3+11:128*3+8] << 2) - 32'd8),
                 .pktID(in_meta_data.pktID), .flits(in_meta_data.flits), .pkt_flags(PKT_ETH), .pkt_queue_id(0), .padding(0),   .i_meta_valid(1),
                 .tcp_flags({in_pkt_data[128+8], in_pkt_data[128+7], in_pkt_data[128+6], in_pkt_data[128+5], in_pkt_data[128+4], in_pkt_data[128+3], in_pkt_data[128+2], in_pkt_data[128+1], in_pkt_data[128+0]}),
                 .tcp_window(0), .tcp_checksum(0), .tcp_urg_pointer(0));

    
    pkt_data_pt1 = {$urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**24-1)};
    pkt_data_pt2 = {$urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1),
                    $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1)};
    
    $display("   c.1- Test with ip_prot = PROT_UDP, disable_pcie = 0 and all control signals enabled so out_meta_data is updated.");
    // Set pkt_data ip_prot (bits 327 to 320) to PROT_UDP.
    // Set all control signas: out_meta_ready, in_meta_valid, pkt_valid, pkt_sop and pkt_eop to 1, so out_meta_data is updated.
    // Set disable_pcie to 0
    // All others are random or 0 (if unused)
    SetInputs (.prot (0),        .sIP(0),                         .dIP(0),                                    .sPort(0),
               .dPort(0),        .len(0),                         .pktID($urandom_range(0, 2**PKT_AWIDTH-1)), .flits($urandom_range(0, 2**5-1)),
               .tcp_flags(0),    .pkt_flags(0),                   .pkt_queue_id(0),
               .padding(0),      .o_meta_ready(1),                .i_meta_valid(1),                           .dis_pcie(0),
               .pkt_data({pkt_data_pt1, PROT_UDP, pkt_data_pt2}), .pkt_valid(1), .pkt_sop(1),                 .pkt_eop(1),
               .pkt_empty(0),    .pkt_ready(0));
            
    @(negedge clk);

    // Since out_meta_ready, in_meta_valid, pkt_valid, pkt_sop and pkt_eop are set to 1, out_meta_data is updated.
    ValidateTest(.prot(PROT_UDP), .sIP(0), .dIP({in_pkt_data[128*2+15:128*2+0], in_pkt_data[128+127:128+112]}), .sPort(0),
                 .dPort(in_pkt_data[128+95:128+80]), .len(in_pkt_data[128*2+127:128*2+112] - (in_pkt_data[128*3+11:128*3+8] << 2) - 32'd8),
                 .pktID(in_meta_data.pktID), .flits(in_meta_data.flits), .pkt_flags(PKT_PCIE), .pkt_queue_id(0), .padding(0),   .i_meta_valid(1),
                 .tcp_flags({in_pkt_data[128+8], in_pkt_data[128+7], in_pkt_data[128+6], in_pkt_data[128+5], in_pkt_data[128+4], in_pkt_data[128+3], in_pkt_data[128+2], in_pkt_data[128+1], in_pkt_data[128+0]}),
                 .tcp_window(0), .tcp_checksum(0), .tcp_urg_pointer(0));

    
    pkt_data_pt1 = {$urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**24-1)};
    pkt_data_pt2 = {$urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1),
                    $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1)};
    
    $display(" d- Test with ip_prot != PROT_UDP and ip_prot != PROT_TCP, disable_pcie = 1 and all control signals enabled so out_meta_data is updated.");
    // Set pkt_data ip_prot (bits 327 to 320) to any value different than PROT_TCP and PROT_UDP.
    // Set all control signas: out_meta_ready, in_meta_valid, pkt_valid, pkt_sop and pkt_eop to 1, so out_meta_data is updated.
    // Set disable_pcie to 1
    // All others are random or 0 (if unused)
    nx_ip_prot = PROT_TCP;
    while(nx_ip_prot == PROT_TCP || nx_ip_prot == PROT_UDP) begin
        nx_ip_prot = $urandom_range(0, 2**8-1);
    end

    SetInputs (.prot (0),        .sIP(0),                           .dIP(0),                                    .sPort(0),
               .dPort(0),        .len(0),                           .pktID($urandom_range(0, 2**PKT_AWIDTH-1)), .flits($urandom_range(0, 2**5-1)),
               .tcp_flags(0),    .pkt_flags(0),                     .pkt_queue_id(0),
               .padding(0),      .o_meta_ready(1),                  .i_meta_valid(1),                           .dis_pcie(1),
               .pkt_data({pkt_data_pt1, nx_ip_prot, pkt_data_pt2}), .pkt_valid(1), .pkt_sop(1),                 .pkt_eop(1),
               .pkt_empty(0),    .pkt_ready(0));
            
    @(negedge clk);

    // Since out_meta_ready, in_meta_valid, pkt_valid, pkt_sop and pkt_eop are set to 1, out_meta_data is updated.
    ValidateTest(.prot(nx_ip_prot), .sIP(0), .dIP({in_pkt_data[128*2+15:128*2+0], in_pkt_data[128+127:128+112]}), .sPort(0),
                 .dPort(0), .len(in_pkt_data[128*2+127:128*2+112] - (in_pkt_data[128*3+11:128*3+8] << 2) - 32'd8),
                 .pktID(in_meta_data.pktID), .flits(in_meta_data.flits), .pkt_flags(PKT_ETH), .pkt_queue_id(0), .padding(0),   .i_meta_valid(1),
                 .tcp_flags({in_pkt_data[128+8], in_pkt_data[128+7], in_pkt_data[128+6], in_pkt_data[128+5], in_pkt_data[128+4], in_pkt_data[128+3], in_pkt_data[128+2], in_pkt_data[128+1], in_pkt_data[128+0]}),
                 .tcp_window(0), .tcp_checksum(0), .tcp_urg_pointer(0));


    pkt_data_pt1 = {$urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**24-1)};
    pkt_data_pt2 = {$urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1),
                    $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1), $urandom_range(0,2**32-1)};

    $display("   d.1- Test with ip_prot != PROT_UDP and ip_prot != PROT_TCP, disable_pcie = 0 and all control signals enabled so out_meta_data is updated.");
    // Set pkt_data ip_prot (bits 327 to 320) to any value different than PROT_TCP and PROT_UDP.
    // Set all control signas: out_meta_ready, in_meta_valid, pkt_valid, pkt_sop and pkt_eop to 1, so out_meta_data is updated.
    // Set disable_pcie to 0
    // All others are random or 0 (if unused)
    nx_ip_prot = PROT_TCP;
    while(nx_ip_prot == PROT_TCP || nx_ip_prot == PROT_UDP) begin
        nx_ip_prot = $urandom_range(0, 2**8-1);
    end

    SetInputs (.prot (0),        .sIP(0),                           .dIP(0),                                    .sPort(0),
               .dPort(0),        .len(0),                           .pktID($urandom_range(0, 2**PKT_AWIDTH-1)), .flits($urandom_range(0, 2**5-1)),
               .tcp_flags(0),    .pkt_flags(0),                     .pkt_queue_id(0),
               .padding(0),      .o_meta_ready(1),                  .i_meta_valid(1),                           .dis_pcie(0),
               .pkt_data({pkt_data_pt1, nx_ip_prot, pkt_data_pt2}), .pkt_valid(1), .pkt_sop(1),                 .pkt_eop(1),
               .pkt_empty(0),    .pkt_ready(0));
            
    @(negedge clk);

    // Since out_meta_ready, in_meta_valid, pkt_valid, pkt_sop and pkt_eop are set to 1, out_meta_data is updated.
    ValidateTest(.prot(nx_ip_prot), .sIP(0), .dIP({in_pkt_data[128*2+15:128*2+0], in_pkt_data[128+127:128+112]}), .sPort(0),
                 .dPort(0), .len(in_pkt_data[128*2+127:128*2+112] - (in_pkt_data[128*3+11:128*3+8] << 2) - 32'd8),
                 .pktID(in_meta_data.pktID), .flits(in_meta_data.flits), .pkt_flags(PKT_PCIE), .pkt_queue_id(0), .padding(0),   .i_meta_valid(1),
                 .tcp_flags({in_pkt_data[128+8], in_pkt_data[128+7], in_pkt_data[128+6], in_pkt_data[128+5], in_pkt_data[128+4], in_pkt_data[128+3], in_pkt_data[128+2], in_pkt_data[128+1], in_pkt_data[128+0]}),
                 .tcp_window(0), .tcp_checksum(0), .tcp_urg_pointer(0));

endtask

initial begin
    clk = 0;
    rst = 0;
    // Set all inputs to 0
    SetInputs (.prot (0),     .sIP(0),          .dIP  (0),        .sPort(0),
               .dPort(0),     .len(0),          .pktID(0),        .flits(0),
               .tcp_flags(0), .pkt_flags(0),    .pkt_queue_id(0),
               .padding(0),   .o_meta_ready(0), .i_meta_valid(0), .dis_pcie(0),
               .pkt_data(0),  .pkt_valid(0),    .pkt_sop(0),      .pkt_eop(0),
               .pkt_empty(0), .pkt_ready(0));

    @(negedge clk);
    rst = 1;
    @(negedge clk);
    
    // After reset, out_meta_valid must be 0
    if(out_meta_valid != 0) begin
        $error("FAIL! out_meta_valid was not 0 after reset");
    end

    rst = 0;
    @(negedge clk);
    
    $display("\n--- Parser ---\n");
    MainTest();
                
    @(negedge clk);

    $finish();
end

endmodule
