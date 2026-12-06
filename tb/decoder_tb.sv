`timescale 1ns/1ps

module decoder_tb;

    logic [31:0] instruction;

    logic [6:0] opcode;
    logic [4:0] rd;
    logic [2:0] funct3;
    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [6:0] funct7;

    logic reg_write;
    logic alu_src;
    logic mem_read;
    logic mem_write;
    logic branch;
    logic jump;
    logic [1:0] alu_op;

    integer pass_count;
    integer fail_count;

    decoder uut (
        .instruction(instruction),
        .opcode(opcode),
        .rd(rd),
        .funct3(funct3),
        .rs1(rs1),
        .rs2(rs2),
        .funct7(funct7),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .branch(branch),
        .jump(jump),
        .alu_op(alu_op)
    );

    task check_control(
        input logic expected_reg_write,
        input logic expected_alu_src,
        input logic expected_mem_read,
        input logic expected_mem_write,
        input logic expected_branch,
        input logic expected_jump,
        input logic [1:0] expected_alu_op,
        input [8*30-1:0] test_name
    );
        begin
            #1;

            if (
                reg_write == expected_reg_write &&
                alu_src   == expected_alu_src   &&
                mem_read  == expected_mem_read  &&
                mem_write == expected_mem_write &&
                branch    == expected_branch   &&
                jump      == expected_jump     &&
                alu_op    == expected_alu_op
            ) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("  reg_write=%b alu_src=%b mem_read=%b",
                         reg_write, alu_src, mem_read);
                $display("  mem_write=%b branch=%b jump=%b alu_op=%b",
                         mem_write, branch, jump, alu_op);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("decoder.vcd");
        $dumpvars(0, decoder_tb);

        pass_count = 0;
        fail_count = 0;
        instruction = 32'b0;

        // ADD: R-type
        instruction = 32'h002081B3;
        check_control(1, 0, 0, 0, 0, 0, 2'b10, "ADD");

        // SUB: R-type
        instruction = 32'h402081B3;
        check_control(1, 0, 0, 0, 0, 0, 2'b10, "SUB");

        // ADDI
        instruction = 32'h00500093;
        check_control(1, 1, 0, 0, 0, 0, 2'b00, "ADDI");

        // LW
        instruction = 32'h00002083;
        check_control(1, 1, 1, 0, 0, 0, 2'b00, "LW");

        // SW
        instruction = 32'h00202023;
        check_control(0, 1, 0, 1, 0, 0, 2'b00, "SW");

        // BEQ
        instruction = 32'h00208463;
        check_control(0, 0, 0, 0, 1, 0, 2'b01, "BEQ");

        // JAL
        instruction = 32'h008000EF;
        check_control(1, 0, 0, 0, 0, 1, 2'b00, "JAL");

        // Unsupported opcode
        instruction = 32'hFFFFFFFF;
        check_control(0, 0, 0, 0, 0, 0, 2'b00,
                      "Unsupported instruction");

        $display("");
        $display("==============================");
        $display("   DECODER TEST SUMMARY");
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
