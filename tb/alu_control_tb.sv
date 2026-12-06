
`timescale 1ns/1ps

module alu_control_tb;

    logic [1:0] alu_op;
    logic [2:0] funct3;
    logic funct7_bit30;
    logic [3:0] alu_control_out;

    integer pass_count;
    integer fail_count;

    alu_control uut (
        .alu_op(alu_op),
        .funct3(funct3),
        .funct7_bit30(funct7_bit30),
        .alu_control_out(alu_control_out)
    );

    task check_control(
        input [3:0] expected,
        input [8*30-1:0] test_name
    );
        begin
            #1;
            if (alu_control_out === expected) begin
                $display("PASS: %0s | Control = %b",
                         test_name, alu_control_out);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("Expected = %b, Actual = %b",
                         expected, alu_control_out);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("alu_control.vcd");
        $dumpvars(0, alu_control_tb);

        pass_count = 0;
        fail_count = 0;

        // Load/store: ADD
        alu_op = 2'b00; funct3 = 3'b010; funct7_bit30 = 0;
        check_control(4'b0000, "Load/store ADD");

        // Branch: SUB
        alu_op = 2'b01; funct3 = 3'b000; funct7_bit30 = 0;
        check_control(4'b0001, "Branch SUB");

        // R-type ADD
        alu_op = 2'b10; funct3 = 3'b000; funct7_bit30 = 0;
        check_control(4'b0000, "R-type ADD");

        // R-type SUB
        alu_op = 2'b10; funct3 = 3'b000; funct7_bit30 = 1;
        check_control(4'b0001, "R-type SUB");

        // AND
        alu_op = 2'b10; funct3 = 3'b111; funct7_bit30 = 0;
        check_control(4'b0010, "AND");

        // OR
        alu_op = 2'b10; funct3 = 3'b110; funct7_bit30 = 0;
        check_control(4'b0011, "OR");

        // XOR
        alu_op = 2'b10; funct3 = 3'b100; funct7_bit30 = 0;
        check_control(4'b0100, "XOR");

        // SLL
        alu_op = 2'b10; funct3 = 3'b001; funct7_bit30 = 0;
        check_control(4'b0101, "SLL");

        // SRL
        alu_op = 2'b10; funct3 = 3'b101; funct7_bit30 = 0;
        check_control(4'b0110, "SRL");

        // SRA
        alu_op = 2'b10; funct3 = 3'b101; funct7_bit30 = 1;
        check_control(4'b0111, "SRA");

        // SLT
        alu_op = 2'b10; funct3 = 3'b010; funct7_bit30 = 0;
        check_control(4'b1000, "SLT");

        // SLTU
        alu_op = 2'b10; funct3 = 3'b011; funct7_bit30 = 0;
        check_control(4'b1001, "SLTU");

        // Unsupported ALU operation
        alu_op = 2'b11; funct3 = 3'b000; funct7_bit30 = 0;
        check_control(4'b0000, "Default operation");

        $display("");
        $display("==============================");
        $display(" ALU CONTROL TEST SUMMARY");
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
