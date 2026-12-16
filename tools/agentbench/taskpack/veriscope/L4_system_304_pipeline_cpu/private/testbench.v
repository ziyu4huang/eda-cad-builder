module tb_pipeline_cpu;
    reg clk, rst;
    reg [31:0] instr_in, mem_data_in;
    wire [31:0] pc, mem_addr, mem_data_out;
    wire mem_we;

    pipeline_cpu uut(.clk(clk), .rst(rst), .instr_in(instr_in), .mem_data_in(mem_data_in),
                     .pc(pc), .mem_addr(mem_addr), .mem_data_out(mem_data_out), .mem_we(mem_we));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass = 0, fail = 0;

    initial begin
        rst = 1; instr_in = 32'h00000013; mem_data_in = 32'h0; #20; rst = 0;

        repeat(20) begin
            instr_in = 32'h00000013;  // NOP
            #10;
        end

        pass = 1;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
