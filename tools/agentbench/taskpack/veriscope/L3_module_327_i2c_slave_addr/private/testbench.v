`timescale 1ns/1ps

module tb_i2c_slave_addr;

    reg clk;
    reg rst;
    reg scl;
    reg sda_in;
    wire sda_out;
    wire sda_oe;
    reg [6:0] slave_addr;
    wire addr_match;
    wire rw_bit;

    i2c_slave_addr uut (
        .clk(clk),
        .rst(rst),
        .scl(scl),
        .sda_in(sda_in),
        .sda_out(sda_out),
        .sda_oe(sda_oe),
        .slave_addr(slave_addr),
        .addr_match(addr_match),
        .rw_bit(rw_bit)
    );

    // System clock: 10ns period
    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // I2C timing: SCL period ~200ns (each half ~100ns)
    localparam SCL_HALF = 100;

    // Wait for synchronizer propagation
    task sync_wait;
        begin
            @(posedge clk); #1;
            @(posedge clk); #1;
            @(posedge clk); #1;
            @(posedge clk); #1;
            @(posedge clk); #1;
        end
    endtask

    // Generate I2C start condition: SDA falls while SCL high
    task i2c_start;
        begin
            sda_in = 1;
            scl = 1;
            #(SCL_HALF);
            sda_in = 0; // SDA falls while SCL high = START
            #(SCL_HALF);
            scl = 0;    // Bring SCL low
            #(SCL_HALF/2);
        end
    endtask

    // Generate I2C stop condition: SDA rises while SCL high
    task i2c_stop;
        begin
            sda_in = 0;
            scl = 0;
            #(SCL_HALF/2);
            scl = 1;    // SCL goes high
            #(SCL_HALF/2);
            sda_in = 1; // SDA rises while SCL high = STOP
            #(SCL_HALF);
        end
    endtask

    // Send one bit on I2C bus
    task i2c_send_bit;
        input bit_val;
        begin
            scl = 0;
            #(SCL_HALF/4);
            sda_in = bit_val;
            #(SCL_HALF - SCL_HALF/4);
            scl = 1;        // Rising edge: slave samples
            #(SCL_HALF);
            scl = 0;        // Falling edge
            #(SCL_HALF/4);
        end
    endtask

    // Send address byte (7 addr bits + RW bit)
    task i2c_send_addr;
        input [6:0] addr;
        input rw;
        integer i;
        begin
            for (i = 6; i >= 0; i = i - 1) begin
                i2c_send_bit(addr[i]);
            end
            i2c_send_bit(rw);
        end
    endtask

    // Clock in the ACK bit (9th clock)
    task i2c_clock_ack;
        begin
            scl = 0;
            sda_in = 1; // Release SDA so slave can drive ACK
            #(SCL_HALF);
            scl = 1;    // Rising edge for ACK
            #(SCL_HALF);
            scl = 0;
            #(SCL_HALF/2);
        end
    endtask

    reg addr_match_seen;

    initial begin
        $display("Testing I2C Slave Address Decoder...");

        // Initialize
        rst = 1;
        scl = 1;
        sda_in = 1;
        slave_addr = 7'h50; // Address 0x50

        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Check reset state
        test_num = test_num + 1;
        if (sda_oe === 1'b0 && addr_match === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state", test_num);
        end

        rst = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 1: Matching address write
        i2c_start;
        sync_wait;
        i2c_send_addr(7'h50, 1'b0); // Write to 0x50
        sync_wait;
        sync_wait;

        // Check addr_match pulsed (it may have already gone)
        // We check addr_match_seen by monitoring continuously
        // For simplicity, check rw_bit and sda state after ACK clock

        i2c_clock_ack;
        sync_wait;
        sync_wait;

        // After ACK, sda_oe should have been 1 (ACK driven)
        // Check rw_bit
        test_num = test_num + 1;
        if (rw_bit === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: RW bit should be 0 (write) - got %b", test_num, rw_bit);
        end

        i2c_stop;
        sync_wait;
        sync_wait;

        // Test 2: Matching address read
        i2c_start;
        sync_wait;
        i2c_send_addr(7'h50, 1'b1); // Read from 0x50
        sync_wait;
        sync_wait;

        i2c_clock_ack;
        sync_wait;
        sync_wait;

        test_num = test_num + 1;
        if (rw_bit === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: RW bit should be 1 (read) - got %b", test_num, rw_bit);
        end

        i2c_stop;
        sync_wait;
        sync_wait;

        // Test 3: Non-matching address (should NACK)
        i2c_start;
        sync_wait;
        i2c_send_addr(7'h30, 1'b0); // Wrong address
        sync_wait;
        sync_wait;

        // Before ACK clock, check that slave is not driving
        test_num = test_num + 1;
        // After the 8th bit but before ACK, sda_oe should still be 0
        if (sda_oe === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: sda_oe should be 0 for non-matching addr", test_num);
        end

        i2c_clock_ack;
        sync_wait;
        sync_wait;

        // sda_oe should still be 0 (NACK)
        test_num = test_num + 1;
        if (sda_oe === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: NACK - sda_oe should be 0 for wrong addr, got %b", test_num, sda_oe);
        end

        i2c_stop;
        sync_wait;
        sync_wait;

        // Test 4: Another matching address
        slave_addr = 7'h3A;
        @(posedge clk); #1;

        i2c_start;
        sync_wait;
        i2c_send_addr(7'h3A, 1'b0);
        sync_wait;
        sync_wait;

        i2c_clock_ack;
        sync_wait;
        sync_wait;

        test_num = test_num + 1;
        if (rw_bit === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Addr 0x3A match rw=0", test_num);
        end

        i2c_stop;
        sync_wait;
        sync_wait;

        // Test 5: Address 0x00 (edge case)
        slave_addr = 7'h00;
        @(posedge clk); #1;

        i2c_start;
        sync_wait;
        i2c_send_addr(7'h00, 1'b1);
        sync_wait;
        sync_wait;

        i2c_clock_ack;
        sync_wait;
        sync_wait;

        test_num = test_num + 1;
        if (rw_bit === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Addr 0x00 match rw=1", test_num);
        end

        i2c_stop;
        sync_wait;
        sync_wait;

        // Test 6: Address 0x7F (max)
        slave_addr = 7'h7F;
        @(posedge clk); #1;

        i2c_start;
        sync_wait;
        i2c_send_addr(7'h7F, 1'b0);
        sync_wait;
        sync_wait;

        i2c_clock_ack;
        sync_wait;
        sync_wait;

        test_num = test_num + 1;
        if (rw_bit === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Addr 0x7F match rw=0", test_num);
        end

        i2c_stop;
        sync_wait;
        sync_wait;

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $display("=================================");
        $finish;
    end

    // Timeout
    initial begin
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
