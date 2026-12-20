`timescale 1ns/1ps

module tb_friscv_scfifo();

    // Parameters for the DUT
    parameter PASS_THRU   = 0; // Set to 1 if you want to test pass-thru
    parameter ADDR_WIDTH  = 4;
    parameter DATA_WIDTH  = 8;

    // Clock and reset
    reg aclk;
    reg aresetn;
    reg srst;
    reg flush;
    reg [DATA_WIDTH-1:0] data_in;
    reg push;
    reg pull;
    wire full, afull, empty, aempty;
    wire [DATA_WIDTH-1:0] data_out;

    // Instantiate DUT
    friscv_scfifo #(
        .PASS_THRU(PASS_THRU),
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .aclk(aclk),
        .aresetn(aresetn),
        .srst(srst),
        .flush(flush),
        .data_in(data_in),
        .push(push),
        .full(full),
        .afull(afull),
        .data_out(data_out),
        .pull(pull),
        .empty(empty),
        .aempty(aempty)
    );

    // Clock generator
    initial begin
        aclk = 0;
        forever #5 aclk = ~aclk; // 10ns period
    end

    // Task: Apply synchronous and async resets
    task automatic reset_dut();
        begin
            aresetn = 0;
            srst    = 0;
            flush   = 0;
            push    = 0;
            pull    = 0;
            data_in = '0;
            repeat (2) @(posedge aclk);
            aresetn = 1;
            @(posedge aclk);
        end
    endtask

    // Test 1: Reset/initial state
    task automatic test_reset();
        begin
            $display("---- Test 1: Reset ----");
            reset_dut();
            @(posedge aclk);
            $display("empty = %0b", full);
            $display("full = %0b", full);
            assert(empty === 1) else $error("FIFO should be empty after reset");
            assert(full  === 0) else $error("FIFO should not be full after reset");
        end
    endtask

    // Test 2: Simple push and pop
    task automatic test_simple_push_pop();
        reg [DATA_WIDTH-1:0] test_val;
        begin
            $display("---- Test 2: Simple Push-Pop ----");
            reset_dut();

            test_val = 8'h5A;
            data_in = test_val;
            push = 1;
            @(posedge aclk);
            push = 0;
            @(posedge aclk);
            $display("data_out = %0h", data_out); 
            // Check output before pop (FIFO should show value)
            assert(data_out === test_val)
                else $error("Output before pop (%h) did not match input (%h)", data_out, test_val);

            // Pop
            pull = 1;
            @(posedge aclk);
            pull = 0;
            @(posedge aclk);
            $display("empty = %0b", empty);
            // FIFO should now be empty
            assert(empty === 1)
                else $error("FIFO should be empty after pop");
        end
    endtask

    // Test 3: Overflow protection
    task automatic test_fifo_overflow();
        integer i;
        integer depth;
        begin
            $display("---- Test 3: Overflow Protection ----");
            reset_dut();
            depth = 1 << ADDR_WIDTH;

            // Fill the FIFO
            for (i = 0; i < depth; i = i + 1) begin
                data_in = i;
                push = 1;
                @(posedge aclk);
                push = 0;
                @(posedge aclk);
            end
            $display("full = %0b", full);
            // Should be full now
            assert(full === 1) else $error("FIFO should be full after max pushes");

            // Try to push once more (should not take data)
            data_in = 8'hAA;
            push = 1;
            @(posedge aclk);
            push = 0;
            @(posedge aclk);
            $display("full = %0b", full);
            assert(full === 1) else $error("FIFO should remain full after overflow push");
        end
    endtask

    // Test 4: Underflow protection
    task automatic test_fifo_underflow();
        begin
            $display("---- Test 4: Underflow Protection ----");
            reset_dut();

            // Try to pop when empty
            pull = 1;
            @(posedge aclk);
            pull = 0;
            @(posedge aclk);
            $display("empty = %0b", empty);
            assert(empty === 1) else $error("FIFO should remain empty after underflow pop");
        end
    endtask

    // Test 5: Flush and pass-thru (if enabled)
    task automatic test_flush_and_pass_thru();
        reg [DATA_WIDTH-1:0] test_val1, val2;
        begin
            $display("---- Test 5: Flush/Pass-Thru ----");
            reset_dut();

            test_val1 = 8'h1C;
            data_in = test_val1;
            push = 1;
            @(posedge aclk);
            push = 0;
            @(posedge aclk);

            // Now flush before pop
            flush = 1;
            @(posedge aclk);
            flush = 0;
            @(posedge aclk);
            $display("empty = %0b", empty);
            assert(empty === 1) else $error("FIFO should be empty after flush");

            // Pass-thru test (if PASS_THRU)
            if (PASS_THRU) begin
                val2 = 8'hA5;
                data_in = val2;
                pull = 1;
                @(posedge aclk);
                @(posedge aclk); // Give combinational pass-thru time
                pull = 0;
                $display("data_out = %0h", data_out);
                assert(data_out === val2)
                    else $error("PASS_THRU failed to pass input directly to output");
            end
        end
    endtask

    // Main stimulus sequence
    initial begin
        test_reset();
        test_simple_push_pop();
        test_fifo_overflow();
        test_fifo_underflow();
        test_flush_and_pass_thru();
        $display("All tests completed!");
        $finish;
    end

endmodule

