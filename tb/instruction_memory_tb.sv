
`timescale 1ns/1ps

module instruction_memory_tb;

    logic [31:0] address;
    logic [31:0] instruction;

    integer pass_count = 0;
    integer fail_count = 0;

    instruction_memory #(.DEPTH(4)) uut (
        .address(address),
        .instruction(instruction)
    );

    task check_instruction(
        input [31:0] expected,
        input [8*35-1:0] test_name
    );
        begin
            #1;
            if (instruction === expected) begin
                $display("PASS: %0s | Instruction = %h",
                         test_name, instruction);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("Expected = %h, Actual = %h",
                         expected, instruction);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("instruction_memory.vcd");
        $dumpvars(0, instruction_memory_tb);

        // Test 1: Address 0 contains default NOP
        address = 32'd0;
        check_instruction(32'h00000013, "Address zero");

        // Test 2: Address 4 contains default NOP
        address = 32'd4;
        check_instruction(32'h00000013, "Address four");

        // Test 3: Address 8 contains default NOP
        address = 32'd8;
        check_instruction(32'h00000013, "Address eight");

        // Test 4: Unaligned address returns NOP
        address = 32'd2;
        check_instruction(32'h00000013, "Unaligned address");

        // Test 5: Address outside DEPTH returns NOP
        address = 32'd16;
        check_instruction(32'h00000013, "Out of range");

        $display("");
        $display("==============================");
        $display(" INSTRUCTION MEMORY SUMMARY");
        $display("==============================");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule
