module tb;

// Interface signals
logic        clk;
logic        rst;
logic        stall;
logic [31:0] initval;
tuple_t      tuple_in;
logic        tuple_in_valid;
logic        hashed_valid;
logic [31:0] hashed;

hash_func uu_hash_func(
    .clk           (clk           ),
    .rst           (rst           ),
    .stall         (stall         ),
    .tuple_in      (tuple_in      ),
    .initval       (initval       ),
    .tuple_in_valid(tuple_in_valid),
    .hashed        (hashed        ),
    .hashed_valid  (hashed_valid  )
);

// TB signals
bool test_result;

initial begin
    $dumpfile("test.vcd");
    $dumpvars(0,tb);
end

always #5 clk = ~clk;

task SetInputs (logic in_stall, logic [31:0] in_initval, logic [31:0] in_sIP, logic [31:0] in_dIP,
                logic [15:0] in_sPort, logic [15:0] in_dPort, logic in_tuple_in_valid);
    stall = in_stall;
    initval = in_initval;
    tuple_in.sIP = in_sIP;
    tuple_in.dIP = in_dIP;
    tuple_in.sPort = in_sPort;
    tuple_in.dPort = in_dPort;
    tuple_in_valid = in_tuple_in_valid;
endtask

task ValidateTest(logic out_hashed_valid, logic [31:0] out_hashed);
    if(hashed_valid !== out_hashed_valid) begin
        test_result = 1;
        $error("FAIL! Expected hashed_valid was %h, received %h", out_hashed_valid, hashed_valid);
    end
    if(hashed !== out_hashed) begin
        test_result = 1;
        $error("FAIL! Expected hashed was %h, received %h", out_hashed, hashed);
    end
endtask

task MainTest();
    // In this test, right after reset, the stall is always set to 1. All other values are randomized.
    $display("  1- First stall test. Run for 15 cycles");
    test_result = 0;
    for(int i = 0; i < 15; i++) begin
        SetInputs (.in_stall(1), .in_initval($urandom_range(0, 2**32-1)), .in_sIP($urandom_range(0, 2**32-1)), .in_dIP($urandom_range(0, 2**32-1)),
                   .in_sPort($urandom_range(0, 2**16-1)), .in_dPort($urandom_range(0, 2**16-1)), .in_tuple_in_valid($urandom_range(0, 1)));
        @(negedge clk);
        ValidateTest(.out_hashed_valid(0), .out_hashed(0));
    end
    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    // Test with fixed input data and stall at 0.
    $display("  2- Test with fixed inputs and stall disabled. Run for 15 cycles");
    test_result = 0;
    for(int i = 0; i < 15; i++) begin
        SetInputs (.in_stall(0), .in_initval(32'h01234567), .in_sIP(32'hfedcba98), .in_dIP(32'hbebacafe),
                   .in_sPort(16'hb1fe), .in_dPort(16'hdead), .in_tuple_in_valid(1));
        @(negedge clk);
        // The block has 8 cycles latency
        // Since the inputs don't change, the output remain the same after being set
        if(i >= 7) begin
            ValidateTest(.out_hashed_valid(1), .out_hashed(32'h280d218a));
        end else begin
            ValidateTest(.out_hashed_valid(0), .out_hashed(0));
        end
    end
    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    // Second stall test. The output data must remain unchanged
    $display("  3- Second stall test. Run for 15 cycles");
    test_result = 0;
    for(int i = 0; i < 15; i++) begin
        SetInputs (.in_stall(1), .in_initval($urandom_range(0, 2**32-1)), .in_sIP($urandom_range(0, 2**32-1)), .in_dIP($urandom_range(0, 2**32-1)),
                   .in_sPort($urandom_range(0, 2**16-1)), .in_dPort($urandom_range(0, 2**16-1)), .in_tuple_in_valid($urandom_range(0, 1)));
        @(negedge clk);
        // Since stall = 1, the output must remain unchanged
        ValidateTest(.out_hashed_valid(1), .out_hashed(32'h280d218a));
    end
    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    // Test with first setting the input, then changing it to a different value
    $display("  4- Test with input changing in the middle of the operation. Stall disabled.");
    test_result = 0;
    for(int i = 0; i < 10; i++) begin
        // Iteration 0, set the inputs. Then, set the inputs to a different value.
        if(i == 0) begin
            SetInputs (.in_stall(0), .in_initval(32'h98765432), .in_sIP(32'h01feba25), .in_dIP(32'h142eb4f5),
                       .in_sPort(16'h5784), .in_dPort(16'hbb47), .in_tuple_in_valid(0));
        end else begin
            SetInputs (.in_stall(0), .in_initval(32'hab1058f9), .in_sIP(32'h0017ff1a), .in_dIP(32'h953ddc30),
                       .in_sPort(16'hf71a), .in_dPort(16'h0a26), .in_tuple_in_valid(1));
        end
        @(negedge clk);
        // The block has 8 cycles latency
        // After that, the output is set, then set again, given it changed 1 cycle after it was set
        if(i < 7) begin
            ValidateTest(.out_hashed_valid(1), .out_hashed(32'h280d218a));
        end else if (i == 7) begin
            ValidateTest(.out_hashed_valid(0), .out_hashed(32'hf210fb31));
        end else begin
            ValidateTest(.out_hashed_valid(1), .out_hashed(32'h197c93ba));
        end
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
    $display("---------------------");
    $display("Reset test");
    // Set all inputs to 0 and stall to 1
    SetInputs (.in_stall(1), .in_initval(0), .in_sIP(0), .in_dIP(0),
                .in_sPort(0), .in_dPort(0), .in_tuple_in_valid(0));

    @(negedge clk);
    rst = 1;
    @(negedge clk);
    rst = 0;
    @(negedge clk);
    test_result = 0;
    ValidateTest(.out_hashed_valid(0), .out_hashed(0));
    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    
    $display("---------------------");
    $display("Main test");
    MainTest();

    $display("---------------------");
    $display("Second reset test");
    test_result = 0;
    // Set all inputs to 0
    SetInputs (.in_stall(0), .in_initval(0), .in_sIP(0), .in_dIP(0),
                .in_sPort(0), .in_dPort(0), .in_tuple_in_valid(0));

    @(negedge clk);
    rst = 1;
    @(negedge clk);
    rst = 0;
    ValidateTest(.out_hashed_valid(0), .out_hashed(0));
    if(test_result) begin
        $display("Test failed");
    end else begin
        $display("Test passed");
    end

    $display("---------------------");
    $display("Rerun main test");
    MainTest();
    $display("---------------------");
    
    @(negedge clk);



    $finish();
end

endmodule
