`timescale 1ns/1ps

module tb_minimal_soc;

    reg clk, rst;
    wire uart_tx;
    wire timer_irq;

    minimal_soc uut (
        .clk(clk),
        .rst(rst),
        .uart_tx(uart_tx),
        .timer_irq(timer_irq)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count;
    integer fail_count;
    integer test_num;
    integer i;
    integer timeout_cnt;
    integer b;
    integer c;

    task reset_cpu;
        begin
            rst = 1;
            @(posedge clk); #1;
            @(posedge clk); #1;
        end
    endtask

    task load_program;
        begin
            for (i = 0; i < 256; i = i + 1) begin
                uut.ram[i] = 8'd0;
            end
        end
    endtask

    task start_cpu;
        begin
            rst = 0;
            @(posedge clk); #1;
        end
    endtask

    task wait_halt;
        begin
            timeout_cnt = 0;
            while (!uut.cpu_halt && timeout_cnt < 10000) begin
                @(posedge clk); #1;
                timeout_cnt = timeout_cnt + 1;
            end
        end
    endtask

    task wait_cycles;
        input integer n;
        integer ci;
        begin
            for (ci = 0; ci < n; ci = ci + 1) begin
                @(posedge clk); #1;
            end
        end
    endtask

    initial begin
        pass_count = 0;
        fail_count = 0;
        test_num = 0;

        $display("==============================================");
        $display("Testing Minimal SoC (Enhanced with 25+ tests)");
        $display("==============================================");

        // ============================================================
        // Test 1: Reset state
        // ============================================================
        reset_cpu;
        test_num = test_num + 1;
        if (uart_tx === 1'b1 && timer_irq === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state - uart_tx=%b timer_irq=%b", test_num, uart_tx, timer_irq);
        end

        // ============================================================
        // Test 2: LDA immediate + HLT
        // ============================================================
        reset_cpu;
        load_program;
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd42;
        uut.ram[2] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd42) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: LDA #42 - A=%0d expected 42", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 3: STA + LDA from memory
        // ============================================================
        reset_cpu;
        load_program;
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd99;
        uut.ram[2] = 8'h03; uut.ram[3] = 8'h80;
        uut.ram[4] = 8'h01; uut.ram[5] = 8'd0;
        uut.ram[6] = 8'h02; uut.ram[7] = 8'h80;
        uut.ram[8] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd99) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: STA/LDA - A=%0d expected 99", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 4: ADD with carry
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #200; STA 0x80; LDA #100; ADD 0x80; HLT
        // 200 + 100 = 300 = 0x12C -> A=0x2C=44, C=1
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd200;
        uut.ram[2] = 8'h03; uut.ram[3] = 8'h80;
        uut.ram[4] = 8'h01; uut.ram[5] = 8'd100;
        uut.ram[6] = 8'h04; uut.ram[7] = 8'h80;
        uut.ram[8] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd44 && uut.cpu_c === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: ADD carry - A=%0d C=%b expected A=44 C=1", test_num, uut.cpu_a, uut.cpu_c);
        end

        // ============================================================
        // Test 5: SUB with borrow
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #50; STA 0x80; LDA #10; SUB 0x80; HLT
        // 10 - 50 = -40 -> A=216, C=1 (borrow)
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd50;
        uut.ram[2] = 8'h03; uut.ram[3] = 8'h80;
        uut.ram[4] = 8'h01; uut.ram[5] = 8'd10;
        uut.ram[6] = 8'h05; uut.ram[7] = 8'h80;
        uut.ram[8] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd216 && uut.cpu_c === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: SUB borrow - A=%0d C=%b expected A=216 C=1", test_num, uut.cpu_a, uut.cpu_c);
        end

        // ============================================================
        // Test 6: INC/DEC with zero flag
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #255; INC; HLT -> A=0, Z=1
        uut.ram[0] = 8'h01; uut.ram[1] = 8'hFF;
        uut.ram[2] = 8'h09;
        uut.ram[3] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd0 && uut.cpu_z === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: INC zero - A=%0d Z=%b expected A=0 Z=1", test_num, uut.cpu_a, uut.cpu_z);
        end

        // ============================================================
        // Test 7: JMP
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #1; JMP 0x06; LDA #2; LDA #3; HLT
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd1;
        uut.ram[2] = 8'h06; uut.ram[3] = 8'h06;
        uut.ram[4] = 8'h01; uut.ram[5] = 8'd2;
        uut.ram[6] = 8'h01; uut.ram[7] = 8'd3;
        uut.ram[8] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd3) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: JMP - A=%0d expected 3", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 8: JZ taken
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #0; JZ 0x06; LDA #1; LDA #99; HLT
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd0;
        uut.ram[2] = 8'h07; uut.ram[3] = 8'h06;
        uut.ram[4] = 8'h01; uut.ram[5] = 8'd1;
        uut.ram[6] = 8'h01; uut.ram[7] = 8'd99;
        uut.ram[8] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd99) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: JZ taken - A=%0d expected 99", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 9: JZ not taken
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #5; JZ 0x06; LDA #77; HLT; LDA #88; HLT
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd5;
        uut.ram[2] = 8'h07; uut.ram[3] = 8'h08;
        uut.ram[4] = 8'h01; uut.ram[5] = 8'd77;
        uut.ram[6] = 8'h0F;
        uut.ram[8] = 8'h01; uut.ram[9] = 8'd88;
        uut.ram[10] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd77) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: JZ not taken - A=%0d expected 77", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 10: JNZ taken
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #5; JNZ 0x06; LDA #1; LDA #33; HLT
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd5;
        uut.ram[2] = 8'h08; uut.ram[3] = 8'h06;
        uut.ram[4] = 8'h01; uut.ram[5] = 8'd1;
        uut.ram[6] = 8'h01; uut.ram[7] = 8'd33;
        uut.ram[8] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd33) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: JNZ taken - A=%0d expected 33", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 11: JNZ not taken
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #0; JNZ 0x08; LDA #55; HLT; LDA #66; HLT
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd0;
        uut.ram[2] = 8'h08; uut.ram[3] = 8'h08;
        uut.ram[4] = 8'h01; uut.ram[5] = 8'd55;
        uut.ram[6] = 8'h0F;
        uut.ram[8] = 8'h01; uut.ram[9] = 8'd66;
        uut.ram[10] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd55) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: JNZ not taken - A=%0d expected 55", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 12: JC / JNC
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #200; STA 0x80; LDA #100; ADD 0x80; (C=1)
        // JC 0x0C; LDA #1; HLT; LDA #2; HLT
        uut.ram[0]  = 8'h01; uut.ram[1]  = 8'd200;
        uut.ram[2]  = 8'h03; uut.ram[3]  = 8'h80;
        uut.ram[4]  = 8'h01; uut.ram[5]  = 8'd100;
        uut.ram[6]  = 8'h04; uut.ram[7]  = 8'h80;  // ADD 0x80 -> carry
        uut.ram[8]  = 8'h10; uut.ram[9]  = 8'h0E;  // JC 0x0E
        uut.ram[10] = 8'h01; uut.ram[11] = 8'd1;   // LDA #1 (skipped)
        uut.ram[12] = 8'h0F;                         // HLT
        uut.ram[14] = 8'h01; uut.ram[15] = 8'd2;   // LDA #2
        uut.ram[16] = 8'h0F;                         // HLT
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd2) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: JC taken - A=%0d expected 2", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 13: JNC taken (no carry)
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #10; STA 0x80; LDA #20; ADD 0x80; (C=0, 30)
        // JNC 0x0E; LDA #1; HLT; LDA #7; HLT
        uut.ram[0]  = 8'h01; uut.ram[1]  = 8'd10;
        uut.ram[2]  = 8'h03; uut.ram[3]  = 8'h80;
        uut.ram[4]  = 8'h01; uut.ram[5]  = 8'd20;
        uut.ram[6]  = 8'h04; uut.ram[7]  = 8'h80;
        uut.ram[8]  = 8'h11; uut.ram[9]  = 8'h0E;  // JNC 0x0E
        uut.ram[10] = 8'h01; uut.ram[11] = 8'd1;
        uut.ram[12] = 8'h0F;
        uut.ram[14] = 8'h01; uut.ram[15] = 8'd7;
        uut.ram[16] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd7) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: JNC taken - A=%0d expected 7", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 14: AND
        // ============================================================
        reset_cpu;
        load_program;
        uut.ram[0] = 8'h01; uut.ram[1] = 8'hFF;
        uut.ram[2] = 8'h0B; uut.ram[3] = 8'h0F;
        uut.ram[4] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'h0F) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: AND - A=%h expected 0F", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 15: OR
        // ============================================================
        reset_cpu;
        load_program;
        uut.ram[0] = 8'h01; uut.ram[1] = 8'hA0;
        uut.ram[2] = 8'h0C; uut.ram[3] = 8'h05;  // OR #0x05
        uut.ram[4] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'hA5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: OR - A=%h expected A5", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 16: NOT
        // ============================================================
        reset_cpu;
        load_program;
        uut.ram[0] = 8'h01; uut.ram[1] = 8'h0F;
        uut.ram[2] = 8'h0D; // NOT
        uut.ram[3] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'hF0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: NOT - A=%h expected F0", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 17: CMP
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #50; CMP #50; HLT -> Z=1, C=0, A=50 unchanged
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd50;
        uut.ram[2] = 8'h0E; uut.ram[3] = 8'd50;
        uut.ram[4] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd50 && uut.cpu_z === 1'b1 && uut.cpu_c === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: CMP equal - A=%0d Z=%b C=%b expected A=50 Z=1 C=0", test_num, uut.cpu_a, uut.cpu_z, uut.cpu_c);
        end

        // ============================================================
        // Test 18: PUSH / POP
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #42; PUSH; LDA #0; POP; HLT -> A=42
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd42;
        uut.ram[2] = 8'h12; // PUSH
        uut.ram[3] = 8'h01; uut.ram[4] = 8'd0;  // LDA #0
        uut.ram[5] = 8'h13; // POP
        uut.ram[6] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd42) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: PUSH/POP - A=%0d expected 42", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 19: CALL / RET
        // ============================================================
        reset_cpu;
        load_program;
        // addr 0: LDA #10
        // addr 2: CALL 0x08  -> pushes PC=4 (return addr), jumps to 0x08
        // addr 4: HLT
        // addr 5: (unused)
        // addr 8: LDA #77
        // addr 10: RET -> pops PC=4, continues at HLT
        uut.ram[0]  = 8'h01; uut.ram[1]  = 8'd10;
        uut.ram[2]  = 8'h14; uut.ram[3]  = 8'h08;  // CALL 0x08
        uut.ram[4]  = 8'h0F;                         // HLT (return here)
        uut.ram[8]  = 8'h01; uut.ram[9]  = 8'd77;   // LDA #77
        uut.ram[10] = 8'h15;                          // RET
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd77) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: CALL/RET - A=%0d expected 77", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 20: UART TX send byte 0x41
        // ============================================================
        reset_cpu;
        load_program;
        uut.ram[0] = 8'h01; uut.ram[1] = 8'h41;
        uut.ram[2] = 8'h03; uut.ram[3] = 8'hF0;
        uut.ram[4] = 8'h0F;
        start_cpu;

        begin : uart_test_20
            reg [7:0] rx_data;
            reg rx_ok;
            rx_ok = 0;
            rx_data = 8'd0;
            // Wait for start bit
            timeout_cnt = 0;
            while (uart_tx === 1'b1 && timeout_cnt < 2000) begin
                @(posedge clk); #1;
                timeout_cnt = timeout_cnt + 1;
            end
            if (uart_tx === 1'b0) begin
                // At start of start bit. Wait to middle of start bit: 8 cycles
                for (b = 0; b < 8; b = b + 1) begin
                    @(posedge clk); #1;
                end
                // Now sample 8 data bits (wait 16 cycles each to get to middle of each data bit)
                for (b = 0; b < 8; b = b + 1) begin
                    for (c = 0; c < 16; c = c + 1) begin
                        @(posedge clk); #1;
                    end
                    rx_data[b] = uart_tx;
                end
                // Wait for stop bit
                for (c = 0; c < 16; c = c + 1) begin
                    @(posedge clk); #1;
                end
                if (uart_tx === 1'b1) begin
                    rx_ok = 1;
                end
            end
            test_num = test_num + 1;
            if (rx_ok && rx_data === 8'h41) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: UART TX - rx=%h ok=%b expected 41", test_num, rx_data, rx_ok);
            end
        end

        // ============================================================
        // Test 21: Timer enable, compare match, IRQ pulse
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #10; STA 0xF3 (compare=10); LDA #3; STA 0xF2 (enable+IRQ); HLT
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd10;
        uut.ram[2] = 8'h03; uut.ram[3] = 8'hF3;
        uut.ram[4] = 8'h01; uut.ram[5] = 8'h03;
        uut.ram[6] = 8'h03; uut.ram[7] = 8'hF2;
        uut.ram[8] = 8'h0F;
        start_cpu;
        begin : timer_test_21
            reg saw_irq;
            saw_irq = 1'b0;
            timeout_cnt = 0;
            while (!saw_irq && timeout_cnt < 500) begin
                @(posedge clk); #1;
                if (timer_irq) saw_irq = 1'b1;
                timeout_cnt = timeout_cnt + 1;
            end
            test_num = test_num + 1;
            if (saw_irq) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: Timer IRQ not seen", test_num);
            end
        end

        // ============================================================
        // Test 22: Timer auto-reload (fires again)
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #5; STA 0xF3; LDA #3; STA 0xF2; then NOP loop waiting
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd5;
        uut.ram[2] = 8'h03; uut.ram[3] = 8'hF3;
        uut.ram[4] = 8'h01; uut.ram[5] = 8'h03;
        uut.ram[6] = 8'h03; uut.ram[7] = 8'hF2;
        // NOP loop to keep CPU running while timer fires
        uut.ram[8]  = 8'h00;
        uut.ram[9]  = 8'h00;
        uut.ram[10] = 8'h00;
        uut.ram[11] = 8'h00;
        uut.ram[12] = 8'h00;
        uut.ram[13] = 8'h00;
        uut.ram[14] = 8'h00;
        uut.ram[15] = 8'h00;
        uut.ram[16] = 8'h00;
        uut.ram[17] = 8'h00;
        uut.ram[18] = 8'h00;
        uut.ram[19] = 8'h00;
        uut.ram[20] = 8'h00;
        uut.ram[21] = 8'h0F;
        start_cpu;
        begin : timer_test_22
            integer irq_count;
            irq_count = 0;
            timeout_cnt = 0;
            while (irq_count < 2 && timeout_cnt < 500) begin
                @(posedge clk); #1;
                if (timer_irq) irq_count = irq_count + 1;
                timeout_cnt = timeout_cnt + 1;
            end
            test_num = test_num + 1;
            if (irq_count >= 2) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: Timer auto-reload - irq_count=%0d expected >=2", test_num, irq_count);
            end
        end

        // ============================================================
        // Test 23: GPIO output
        // ============================================================
        reset_cpu;
        load_program;
        uut.ram[0] = 8'h01; uut.ram[1] = 8'hA5;
        uut.ram[2] = 8'h03; uut.ram[3] = 8'hF5;  // STA 0xF5 (GPIO)
        uut.ram[4] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.gpio_out === 8'hA5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: GPIO - gpio_out=%h expected A5", test_num, uut.gpio_out);
        end

        // ============================================================
        // Test 24: Interrupt: timer IRQ triggers ISR at 0xE0
        // ============================================================
        reset_cpu;
        load_program;
        // Main program at 0x00:
        //   STI; LDA #5; STA 0xF3; LDA #3; STA 0xF2; then NOP loop
        //   After ISR runs, A should be changed
        // ISR at 0xE0:
        //   LDA #0x01; STA 0xF7 (clear IRQ flag); LDA #0xBB; STA 0x70; RETI
        // Main will check mem[0x70] after enough time

        // Main:
        uut.ram[0]  = 8'h17;                        // STI
        uut.ram[1]  = 8'h01; uut.ram[2]  = 8'd5;   // LDA #5
        uut.ram[3]  = 8'h03; uut.ram[4]  = 8'hF3;  // STA 0xF3 (compare=5)
        uut.ram[5]  = 8'h01; uut.ram[6]  = 8'h03;  // LDA #3
        uut.ram[7]  = 8'h03; uut.ram[8]  = 8'hF2;  // STA 0xF2 (enable+IRQ)
        // NOP loop to let timer fire
        uut.ram[9]  = 8'h00;
        uut.ram[10] = 8'h00;
        uut.ram[11] = 8'h00;
        uut.ram[12] = 8'h00;
        uut.ram[13] = 8'h00;
        uut.ram[14] = 8'h00;
        uut.ram[15] = 8'h00;
        uut.ram[16] = 8'h00;
        uut.ram[17] = 8'h00;
        uut.ram[18] = 8'h00;
        uut.ram[19] = 8'h00;
        uut.ram[20] = 8'h00;
        uut.ram[21] = 8'h00;
        uut.ram[22] = 8'h00;
        uut.ram[23] = 8'h00;
        uut.ram[24] = 8'h00;
        uut.ram[25] = 8'h00;
        uut.ram[26] = 8'h00;
        uut.ram[27] = 8'h00;
        uut.ram[28] = 8'h00;
        // After ISR returns, check result and halt
        uut.ram[29] = 8'h02; uut.ram[30] = 8'h70;  // LDA 0x70
        uut.ram[31] = 8'h0F;                         // HLT

        // ISR at 0xE0:
        uut.ram[8'hE0] = 8'h01; uut.ram[8'hE1] = 8'h01;  // LDA #1
        uut.ram[8'hE2] = 8'h03; uut.ram[8'hE3] = 8'hF7;  // STA 0xF7 (clear IRQ)
        uut.ram[8'hE4] = 8'h01; uut.ram[8'hE5] = 8'hBB;  // LDA #0xBB
        uut.ram[8'hE6] = 8'h03; uut.ram[8'hE7] = 8'h70;  // STA 0x70
        uut.ram[8'hE8] = 8'h18;                            // RETI

        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.ram[8'h70] === 8'hBB) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: ISR - ram[0x70]=%h expected BB", test_num, uut.ram[8'h70]);
        end

        // ============================================================
        // Test 25: CLI / STI
        // ============================================================
        reset_cpu;
        load_program;
        // STI; CLI; HLT -> interrupt disabled
        uut.ram[0] = 8'h17; // STI
        uut.ram[1] = 8'h16; // CLI
        uut.ram[2] = 8'h0F; // HLT
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_ie === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: CLI - ie=%b expected 0", test_num, uut.cpu_ie);
        end

        // ============================================================
        // Test 26: RETI restores interrupts
        // ============================================================
        reset_cpu;
        load_program;
        // Test that RETI sets IE=1 by using CALL to simulate
        // We'll push a return address, disable interrupts, then do RETI
        // LDA #0x06; STA 0xEF (push return addr manually); then setup SP
        // Actually simpler: STI; CALL subroutine which does CLI; RETI -> should re-enable IE
        // addr 0: STI
        // addr 1: CALL 0x06
        // addr 3: HLT  (return here with IE=1)
        // addr 6: CLI
        // addr 7: RETI (pop PC, set IE=1)
        uut.ram[0] = 8'h17;                         // STI
        uut.ram[1] = 8'h14; uut.ram[2] = 8'h06;    // CALL 0x06
        uut.ram[3] = 8'h0F;                          // HLT
        uut.ram[6] = 8'h16;                          // CLI
        uut.ram[7] = 8'h18;                          // RETI
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_ie === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: RETI ie - ie=%b expected 1", test_num, uut.cpu_ie);
        end

        // ============================================================
        // Test 27: Loop: compute sum 1+2+...+10 = 55
        // ============================================================
        reset_cpu;
        load_program;
        // Algorithm:
        //   sum = 0  (at addr 0x60)
        //   counter = 10 (at addr 0x61)
        //   one = 1 (at addr 0x62)
        //   loop:
        //     LDA sum; ADD counter; STA sum
        //     LDA counter; SUB one; STA counter
        //     JNZ loop
        //   LDA sum; HLT

        // Data
        uut.ram[8'h60] = 8'd0;    // sum
        uut.ram[8'h61] = 8'd10;   // counter
        uut.ram[8'h62] = 8'd1;    // one

        // Program at 0x00
        // 0x00: LDA 0x60 (sum)
        uut.ram[0]  = 8'h02; uut.ram[1]  = 8'h60;
        // 0x02: ADD 0x61 (counter)
        uut.ram[2]  = 8'h04; uut.ram[3]  = 8'h61;
        // 0x04: STA 0x60 (sum)
        uut.ram[4]  = 8'h03; uut.ram[5]  = 8'h60;
        // 0x06: LDA 0x61 (counter)
        uut.ram[6]  = 8'h02; uut.ram[7]  = 8'h61;
        // 0x08: SUB 0x62 (one)
        uut.ram[8]  = 8'h05; uut.ram[9]  = 8'h62;
        // 0x0A: STA 0x61 (counter)
        uut.ram[10] = 8'h03; uut.ram[11] = 8'h61;
        // 0x0C: JNZ 0x00
        uut.ram[12] = 8'h08; uut.ram[13] = 8'h00;
        // 0x0E: LDA 0x60 (sum)
        uut.ram[14] = 8'h02; uut.ram[15] = 8'h60;
        // 0x10: HLT
        uut.ram[16] = 8'h0F;

        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd55) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Sum 1..10 - A=%0d expected 55", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 28: Subroutine: CALL function that doubles A, RET
        // ============================================================
        reset_cpu;
        load_program;
        // double_a subroutine at 0x20: STA 0x50; ADD 0x50; RET
        // Main: LDA #25; CALL 0x20; HLT -> A=50
        uut.ram[0]  = 8'h01; uut.ram[1]  = 8'd25;  // LDA #25
        uut.ram[2]  = 8'h14; uut.ram[3]  = 8'h20;  // CALL 0x20
        uut.ram[4]  = 8'h0F;                         // HLT

        // Subroutine at 0x20
        uut.ram[8'h20] = 8'h03; uut.ram[8'h21] = 8'h50;  // STA 0x50
        uut.ram[8'h22] = 8'h04; uut.ram[8'h23] = 8'h50;  // ADD 0x50
        uut.ram[8'h24] = 8'h15;                            // RET

        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd50) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Double subroutine - A=%0d expected 50", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 29: UART send multiple bytes (0x48='H', 0x49='I')
        // ============================================================
        reset_cpu;
        load_program;
        // Send 'H' then 'I'
        // LDA #0x48; STA 0xF0; wait_loop: LDA 0xF1; JNZ wait_loop; LDA #0x49; STA 0xF0; HLT
        uut.ram[0]  = 8'h01; uut.ram[1]  = 8'h48;  // LDA #'H'
        uut.ram[2]  = 8'h03; uut.ram[3]  = 8'hF0;  // STA 0xF0 (UART)
        // wait loop: check UART busy
        uut.ram[4]  = 8'h02; uut.ram[5]  = 8'hF1;  // LDA 0xF1
        uut.ram[6]  = 8'h08; uut.ram[7]  = 8'h04;  // JNZ 0x04 (loop while busy)
        // send second byte
        uut.ram[8]  = 8'h01; uut.ram[9]  = 8'h49;  // LDA #'I'
        uut.ram[10] = 8'h03; uut.ram[11] = 8'hF0;  // STA 0xF0
        uut.ram[12] = 8'h0F;                         // HLT

        start_cpu;

        begin : uart_test_29
            reg [7:0] rx1;
            reg [7:0] rx2;
            reg ok1;
            reg ok2;
            ok1 = 0;
            ok2 = 0;
            rx1 = 8'd0;
            rx2 = 8'd0;

            // Receive first byte
            timeout_cnt = 0;
            while (uart_tx === 1'b1 && timeout_cnt < 2000) begin
                @(posedge clk); #1;
                timeout_cnt = timeout_cnt + 1;
            end
            if (uart_tx === 1'b0) begin
                for (b = 0; b < 8; b = b + 1) begin
                    @(posedge clk); #1;
                end
                for (b = 0; b < 8; b = b + 1) begin
                    for (c = 0; c < 16; c = c + 1) begin
                        @(posedge clk); #1;
                    end
                    rx1[b] = uart_tx;
                end
                for (c = 0; c < 16; c = c + 1) begin
                    @(posedge clk); #1;
                end
                if (uart_tx === 1'b1) ok1 = 1;
            end

            // Receive second byte
            timeout_cnt = 0;
            while (uart_tx === 1'b1 && timeout_cnt < 2000) begin
                @(posedge clk); #1;
                timeout_cnt = timeout_cnt + 1;
            end
            if (uart_tx === 1'b0) begin
                for (b = 0; b < 8; b = b + 1) begin
                    @(posedge clk); #1;
                end
                for (b = 0; b < 8; b = b + 1) begin
                    for (c = 0; c < 16; c = c + 1) begin
                        @(posedge clk); #1;
                    end
                    rx2[b] = uart_tx;
                end
                for (c = 0; c < 16; c = c + 1) begin
                    @(posedge clk); #1;
                end
                if (uart_tx === 1'b1) ok2 = 1;
            end

            test_num = test_num + 1;
            if (ok1 && rx1 === 8'h48 && ok2 && rx2 === 8'h49) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: UART multi - rx1=%h(%b) rx2=%h(%b)", test_num, rx1, ok1, rx2, ok2);
            end
        end

        // ============================================================
        // Test 30: DEC with zero flag
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #1; DEC; HLT -> A=0, Z=1
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd1;
        uut.ram[2] = 8'h0A;
        uut.ram[3] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd0 && uut.cpu_z === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: DEC zero - A=%0d Z=%b expected A=0 Z=1", test_num, uut.cpu_a, uut.cpu_z);
        end

        // ============================================================
        // Test 31: NOP does nothing
        // ============================================================
        reset_cpu;
        load_program;
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd88;
        uut.ram[2] = 8'h00; // NOP
        uut.ram[3] = 8'h00; // NOP
        uut.ram[4] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd88) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: NOP - A=%0d expected 88", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 32: SUB without borrow
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #20; STA 0x80; LDA #50; SUB 0x80; HLT -> A=30, C=0
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd20;
        uut.ram[2] = 8'h03; uut.ram[3] = 8'h80;
        uut.ram[4] = 8'h01; uut.ram[5] = 8'd50;
        uut.ram[6] = 8'h05; uut.ram[7] = 8'h80;
        uut.ram[8] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd30 && uut.cpu_c === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: SUB no borrow - A=%0d C=%b expected A=30 C=0", test_num, uut.cpu_a, uut.cpu_c);
        end

        // ============================================================
        // Test 33: CMP less than (A < nn) -> C=1, Z=0
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #10; CMP #20; HLT -> A=10, Z=0, C=1 (borrow)
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd10;
        uut.ram[2] = 8'h0E; uut.ram[3] = 8'd20;
        uut.ram[4] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd10 && uut.cpu_z === 1'b0 && uut.cpu_c === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: CMP less - A=%0d Z=%b C=%b expected A=10 Z=0 C=1", test_num, uut.cpu_a, uut.cpu_z, uut.cpu_c);
        end

        // ============================================================
        // Test 34: ADD without carry
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #10; STA 0x80; LDA #20; ADD 0x80; HLT -> A=30, C=0
        uut.ram[0] = 8'h01; uut.ram[1] = 8'd10;
        uut.ram[2] = 8'h03; uut.ram[3] = 8'h80;
        uut.ram[4] = 8'h01; uut.ram[5] = 8'd20;
        uut.ram[6] = 8'h04; uut.ram[7] = 8'h80;
        uut.ram[8] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'd30 && uut.cpu_c === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: ADD no carry - A=%0d C=%b expected A=30 C=0", test_num, uut.cpu_a, uut.cpu_c);
        end

        // ============================================================
        // Test 35: GPIO read-back
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #0x5A; STA 0xF5; LDA #0; LDA 0xF6; HLT -> A=0x5A
        uut.ram[0] = 8'h01; uut.ram[1] = 8'h5A;
        uut.ram[2] = 8'h03; uut.ram[3] = 8'hF5;
        uut.ram[4] = 8'h01; uut.ram[5] = 8'd0;
        uut.ram[6] = 8'h02; uut.ram[7] = 8'hF6;
        uut.ram[8] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.cpu_a === 8'h5A) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: GPIO readback - A=%h expected 5A", test_num, uut.cpu_a);
        end

        // ============================================================
        // Test 36: Multiple PUSH/POP (stack ordering)
        // ============================================================
        reset_cpu;
        load_program;
        // LDA #11; PUSH; LDA #22; PUSH; POP; STA 0x70; POP; STA 0x71; HLT
        // Pop should give 22 first, then 11 (LIFO)
        uut.ram[0]  = 8'h01; uut.ram[1]  = 8'd11;
        uut.ram[2]  = 8'h12;  // PUSH
        uut.ram[3]  = 8'h01; uut.ram[4]  = 8'd22;
        uut.ram[5]  = 8'h12;  // PUSH
        uut.ram[6]  = 8'h13;  // POP -> A=22
        uut.ram[7]  = 8'h03; uut.ram[8]  = 8'h70;  // STA 0x70
        uut.ram[9]  = 8'h13;  // POP -> A=11
        uut.ram[10] = 8'h03; uut.ram[11] = 8'h71;  // STA 0x71
        uut.ram[12] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.ram[8'h70] === 8'd22 && uut.ram[8'h71] === 8'd11) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Multi PUSH/POP - [70]=%0d [71]=%0d expected 22,11", test_num, uut.ram[8'h70], uut.ram[8'h71]);
        end

        // ============================================================
        // Test 37: Interrupt during execution (nested scenario)
        // Timer fires while CPU is executing NOP loop, ISR writes marker
        // ============================================================
        reset_cpu;
        load_program;
        // Main:
        //   STI
        //   LDA #3; STA 0xF3 (compare=3, fast timer)
        //   LDA #3; STA 0xF2 (enable+IRQ)
        //   NOP loop... then check marker
        // ISR at 0xE0: write 0xAA to 0x70, clear IRQ, disable timer, RETI

        uut.ram[0]  = 8'h17;                         // STI
        uut.ram[1]  = 8'h01; uut.ram[2]  = 8'd3;    // LDA #3
        uut.ram[3]  = 8'h03; uut.ram[4]  = 8'hF3;   // STA 0xF3
        uut.ram[5]  = 8'h01; uut.ram[6]  = 8'h03;   // LDA #3
        uut.ram[7]  = 8'h03; uut.ram[8]  = 8'hF2;   // STA 0xF2
        // NOP padding
        uut.ram[9]  = 8'h00;
        uut.ram[10] = 8'h00;
        uut.ram[11] = 8'h00;
        uut.ram[12] = 8'h00;
        uut.ram[13] = 8'h00;
        uut.ram[14] = 8'h00;
        uut.ram[15] = 8'h00;
        uut.ram[16] = 8'h00;
        uut.ram[17] = 8'h00;
        uut.ram[18] = 8'h00;
        uut.ram[19] = 8'h00;
        uut.ram[20] = 8'h00;
        // After returning from ISR: check marker
        uut.ram[21] = 8'h02; uut.ram[22] = 8'h70;  // LDA 0x70
        uut.ram[23] = 8'h0F;                         // HLT

        // ISR at 0xE0:
        uut.ram[8'hE0] = 8'h01; uut.ram[8'hE1] = 8'hAA;  // LDA #0xAA
        uut.ram[8'hE2] = 8'h03; uut.ram[8'hE3] = 8'h70;  // STA 0x70
        uut.ram[8'hE4] = 8'h01; uut.ram[8'hE5] = 8'h01;  // LDA #1
        uut.ram[8'hE6] = 8'h03; uut.ram[8'hE7] = 8'hF7;  // STA 0xF7 (clear IRQ flag)
        uut.ram[8'hE8] = 8'h01; uut.ram[8'hE9] = 8'h00;  // LDA #0 (disable timer)
        uut.ram[8'hEA] = 8'h03; uut.ram[8'hEB] = 8'hF2;  // STA 0xF2
        uut.ram[8'hEC] = 8'h18;                            // RETI

        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        if (uut.ram[8'h70] === 8'hAA) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Interrupt nested - ram[0x70]=%h expected AA", test_num, uut.ram[8'h70]);
        end

        // ============================================================
        // Test 38: Interrupt flag clear via write to 0xF7
        // ============================================================
        reset_cpu;
        load_program;
        // Enable timer with short compare, let it fire, read flag,
        // then disable timer, clear flag, and read flag again.
        // Timer compare=3, enable+IRQ
        uut.ram[0]  = 8'h01; uut.ram[1]  = 8'd3;
        uut.ram[2]  = 8'h03; uut.ram[3]  = 8'hF3;
        uut.ram[4]  = 8'h01; uut.ram[5]  = 8'h03;
        uut.ram[6]  = 8'h03; uut.ram[7]  = 8'hF2;
        // Wait for flag to be set (NOP loop)
        uut.ram[8]  = 8'h00;
        uut.ram[9]  = 8'h00;
        uut.ram[10] = 8'h00;
        uut.ram[11] = 8'h00;
        uut.ram[12] = 8'h00;
        uut.ram[13] = 8'h00;
        // Read IRQ flag register
        uut.ram[14] = 8'h02; uut.ram[15] = 8'hF7;  // LDA 0xF7
        uut.ram[16] = 8'h03; uut.ram[17] = 8'h70;  // STA 0x70 (save flag=1)
        // Disable timer FIRST to prevent re-fire
        uut.ram[18] = 8'h01; uut.ram[19] = 8'h00;
        uut.ram[20] = 8'h03; uut.ram[21] = 8'hF2;  // STA 0xF2 (disable timer)
        // Now clear IRQ flag
        uut.ram[22] = 8'h01; uut.ram[23] = 8'h01;  // LDA #1
        uut.ram[24] = 8'h03; uut.ram[25] = 8'hF7;  // STA 0xF7 (clear flag)
        // Read flag again - should be 0 now
        uut.ram[26] = 8'h02; uut.ram[27] = 8'hF7;
        uut.ram[28] = 8'h03; uut.ram[29] = 8'h71;  // STA 0x71
        uut.ram[30] = 8'h0F;
        start_cpu;
        wait_halt;
        test_num = test_num + 1;
        // ram[0x70] should have had flag=1, ram[0x71] should be 0 after clear
        if (uut.ram[8'h70] === 8'h01 && uut.ram[8'h71] === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: IRQ flag clear - before=%h after=%h expected 01,00", test_num, uut.ram[8'h70], uut.ram[8'h71]);
        end

        // ============================================================
        // Summary
        // ============================================================
        $display("");
        $display("==============================================");
        $display("Total tests: %0d", test_num);
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $display("==============================================");
        $finish;
    end

    // Global timeout
    initial begin
        #5000000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
