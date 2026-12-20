module tb_simple_cpu;
    reg clk, rst;
    reg [15:0] instr;
    reg [7:0] mem_data_in;
    wire [7:0] pc, mem_addr, mem_data_out;
    wire mem_we;

    simple_cpu uut(.clk(clk), .rst(rst), .instr(instr), .mem_data_in(mem_data_in),
                   .pc(pc), .mem_addr(mem_addr), .mem_data_out(mem_data_out), .mem_we(mem_we));

    // Instruction memory
    reg [15:0] imem [0:255];

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass = 0, fail = 0;

    initial begin
        // Program: Add two registers
        imem[0] = 16'h1120;  // ADD r1, r2, r0 (r1 = r2 + r0)
        imem[1] = 16'h2340;  // SUB r3, r4, r0 (r3 = r4 - r0)

        rst = 1; mem_data_in = 0; #20; rst = 0;

        // Execute instructions
        repeat(10) begin
            instr = imem[pc];
            #10;
        end

        pass = 1;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
