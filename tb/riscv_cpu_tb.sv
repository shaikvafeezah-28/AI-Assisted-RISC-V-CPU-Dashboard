
`timescale 1ns/1ps

module riscv_cpu_tb;

    logic clk;
    logic reset;

    integer expected_x1;
    integer expected_x2;
    integer expected_x3;

    integer i;
    integer cycle_count;
    integer total_instructions;
    integer operation_code;
    real cpi;

    riscv_cpu dut (
        .clk(clk),
        .reset(reset)
    );

    always #5 clk = ~clk;

    initial cycle_count = 0;

    always @(posedge clk) begin
        if (reset)
            cycle_count <= 0;
        else
            cycle_count <= cycle_count + 1;
    end

    always @(posedge clk) begin
        if (!reset && dut.pc_out < 16) begin
            $display(
                "TRACE PC=%0d INSTR=%08h",
                dut.pc_out,
                dut.instruction
            );
        end
    end

    initial begin

        clk = 0;
        reset = 1;

        // Expected input values
        if (!$value$plusargs("X1=%d", expected_x1))
            expected_x1 = 22;

        if (!$value$plusargs("X2=%d", expected_x2))
            expected_x2 = 5;

        if (!$value$plusargs("INSTRUCTIONS=%d", total_instructions))
            total_instructions = 4;

        // Operation codes:
        // 0 = ADD
        // 1 = MUL
        // 2 = DIV
        // 3 = REM

        if (!$value$plusargs("OP=%d", operation_code))
            operation_code = 3;

        // Calculate expected result
        case (operation_code)

            0: expected_x3 = expected_x1 + expected_x2;

            1: expected_x3 = expected_x1 * expected_x2;

            2: begin
                if (expected_x2 == 0)
                    expected_x3 = -1;
                else if (expected_x1 == -2147483648 &&
                         expected_x2 == -1)
                    expected_x3 = -2147483648;
                else
                    expected_x3 = expected_x1 / expected_x2;
            end

            3: begin
                if (expected_x2 == 0)
                    expected_x3 = expected_x1;
                else if (expected_x1 == -2147483648 &&
                         expected_x2 == -1)
                    expected_x3 = 0;
                else
                    expected_x3 = expected_x1 % expected_x2;
            end

            default: expected_x3 = 0;

        endcase

        // Reset CPU
        #20;
        reset = 0;

        // Allow CPU to execute instructions
        #120;

        $display("\n========== CPU RESULTS ==========");

        $display("Register x1 = %0d",
                 $signed(dut.register_file.registers[1]));

        $display("Register x2 = %0d",
                 $signed(dut.register_file.registers[2]));

        $display("Register x3 = %0d",
                 $signed(dut.register_file.registers[3]));

        $display("Memory[0] = %0d",
                 $signed(dut.dmem.memory[0]));

        // Verify CPU results
        if ($signed(dut.register_file.registers[1]) == expected_x1 &&
            $signed(dut.register_file.registers[2]) == expected_x2 &&
            $signed(dut.register_file.registers[3]) == expected_x3 &&
            $signed(dut.dmem.memory[0]) == expected_x3) begin

            $display("CPU TEST PASSED");

        end
        else begin

            $display("CPU TEST FAILED");

            $display("Expected x1 = %0d", expected_x1);
            $display("Expected x2 = %0d", expected_x2);
            $display("Expected x3 = %0d", expected_x3);

        end

        // Register dump
        $display("\n========== REGISTER FILE ==========");
        $display("REGISTER_DUMP_START");

        for (i = 0; i < 32; i = i + 1) begin

            $display("REG x%0d = %0d",
                     i,
                     $signed(dut.register_file.registers[i]));

        end

        $display("REGISTER_DUMP_END");

        // Performance metrics
        cpi = 0.0;

        if (total_instructions > 0)
            cpi = cycle_count * 1.0 / total_instructions;

        $display("\n========== PERFORMANCE METRICS ==========");
        $display("PERFORMANCE_METRICS_START");

        $display("TOTAL_CYCLES = %0d", cycle_count);
        $display("TOTAL_INSTRUCTIONS = %0d", total_instructions);
        $display("CPI = %0.2f", cpi);

        $display("PERFORMANCE_METRICS_END");

        $display("===================================");

        $finish;

    end

endmodule
