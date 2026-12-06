
`timescale 1ns/1ps

module instruction_fields_tb;

    logic [31:0] instruction;
    logic [4:0] rs1, rs2, rd;
    logic [2:0] funct3;
    logic funct7_bit30;
    logic [6:0] opcode;

    integer pass_count = 0;
    integer fail_count = 0;

    instruction_fields uut (
        .instruction(instruction),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .funct3(funct3),
        .funct7_bit30(funct7_bit30),
        .opcode(opcode)
    );

    initial begin
        $dumpfile("instruction_fields.vcd");
        $dumpvars(0, instruction_fields_tb);

        // ADD x3, x1, x2
        instruction = 32'h002081B3;
        #1;
        if (rs1 == 1 && rs2 == 2 && rd == 3 &&
            funct3 == 3'b000 && funct7_bit30 == 0 &&
            opcode == 7'b0110011) begin
            $display("PASS: R-type field extraction");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: R-type field extraction");
            fail_count = fail_count + 1;
        end

        // SUB x5, x6, x7
        instruction = 32'h407302B3;
        #1;
        if (rs1 == 6 && rs2 == 7 && rd == 5 &&
            funct3 == 3'b000 && funct7_bit30 == 1 &&
            opcode == 7'b0110011) begin
            $display("PASS: SUB field extraction");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: SUB field extraction");
            fail_count = fail_count + 1;
        end

        // ADDI x1, x0, 5
        instruction = 32'h00500093;
        #1;
        if (rs1 == 0 && rd == 1 &&
            funct3 == 3'b000 && opcode == 7'b0010011) begin
            $display("PASS: I-type field extraction");
            pass_count = pass_count + 1;
        end else begin
            $display("FAIL: I-type field extraction");
            fail_count = fail_count + 1;
        end

        $display("");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule
