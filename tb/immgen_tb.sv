`timescale 1ns/1ps

module immgen_tb;

    logic [31:0] instruction;
    logic [31:0] immediate;

    integer pass_count;
    integer fail_count;

    immgen uut (
        .instruction(instruction),
        .immediate(immediate)
    );

    task check_immediate(
        input [31:0] expected,
        input [8*30-1:0] test_name
    );
        begin
            #1;

            if (immediate === expected) begin
                $display("PASS: %0s | Immediate = %h",
                         test_name, immediate);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("  Expected = %h, Actual = %h",
                         expected, immediate);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("immgen.vcd");
        $dumpvars(0, immgen_tb);

        pass_count = 0;
        fail_count = 0;
        instruction = 32'b0;

        // I-type ADDI: immediate = +5
        instruction = 32'h00500093;
        check_immediate(32'd5, "I-type positive");

        // I-type ADDI: immediate = -1
        instruction = 32'hFFF00093;
        check_immediate(32'hFFFFFFFF, "I-type negative");

        // S-type SW: immediate = +4
        instruction = 32'h00202223;
        check_immediate(32'd4, "S-type positive");

        // S-type SW: immediate = -4
        instruction = 32'hFE202E23;
        check_immediate(32'hFFFFFFFC, "S-type negative");

        // B-type BEQ: immediate = +8
        instruction = 32'h00208463;
        check_immediate(32'd8, "B-type positive");

        // B-type BEQ: immediate = -4
        instruction = 32'hFE208EE3;
        check_immediate(32'hFFFFFFFC, "B-type negative");

        // J-type JAL: immediate = +8
        instruction = 32'h008000EF;
        check_immediate(32'd8, "J-type positive");

        // J-type JAL: immediate = -4
        instruction = 32'hFFDFF0EF;
        check_immediate(32'hFFFFFFFC, "J-type negative");

        // Unsupported opcode
        instruction = 32'hFFFFFFFF;
        check_immediate(32'b0, "Unsupported instruction");

        $display("");
        $display("==============================");
        $display("    IMMGEN TEST SUMMARY");
        $display("==============================");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("==============================");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;

    end

endmodule
