module tb_cache_direct_mapped;
    reg clk, rst, we;
    reg [31:0] addr, wr_data;
    wire [31:0] rd_data;
    wire hit;

    cache_direct_mapped uut(.clk(clk), .rst(rst), .we(we), .addr(addr),
                            .wr_data(wr_data), .rd_data(rd_data), .hit(hit));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass = 0, fail = 0;

    initial begin
        rst = 1; we = 0; addr = 0; wr_data = 0; #20; rst = 0;

        // Write to cache
        we = 1; addr = 32'h00000000; wr_data = 32'hDEADBEEF; #10;

        // Read from cache
        we = 0; #10;
        if (hit && rd_data === 32'hDEADBEEF) pass++; else fail++;

        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
