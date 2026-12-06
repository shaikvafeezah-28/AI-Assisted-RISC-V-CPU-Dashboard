
`timescale 1ns/1ps

module control_unit_tb;

    logic [6:0] opcode;
    logic reg_write, mem_read, mem_write;
    logic mem_to_reg, alu_src;
    logic [1:0] alu_op;
    logic branch, jump;

    integer pass_count = 0;
    integer fail_count = 0;

    control_unit uut (
        .opcode(opcode),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .alu_src(alu_src),
        .alu_op(alu_op),
        .branch(branch),
        .jump(jump)
    );

    task check_controls(
        input expected_reg_write,
        input expected_mem_read,
        input expected_mem_write,
        input expected_mem_to_reg,
        input expected_alu_src,
        input [1:0] expected_alu_op,
        input expected_branch,
        input expected_jump,
        input [8*25-1:0] test_name
    );
        begin
            #1;
            if ({reg_write, mem_read, mem_write, mem_to_reg,
                 alu_src, alu_op, branch, jump} ===
                {expected_reg_write, expected_mem_read,
                 expected_mem_write, expected_mem_to_reg,
                 expected_alu_src, expected_alu_op,
                 expected_branch, expected_jump}) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: %0s", test_name);
                $display("Actual controls = %b",
                    {reg_write, mem_read, mem_write, mem_to_reg,
                     alu_src, alu_op, branch, jump});
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("control_unit.vcd");
        $dumpvars(0, control_unit_tb);

        // R-type
        opcode = 7'b0110011;
        check_controls(1,0,0,0,0,2'b10,0,0,"R-type");

        // ADDI
        opcode = 7'b0010011;
        check_controls(1,0,0,0,1,2'b10,0,0,"ADDI");

        // LW
        opcode = 7'b0000011;
        check_controls(1,1,0,1,1,2'b00,0,0,"LW");

        // SW
        opcode = 7'b0100011;
        check_controls(0,0,1,0,1,2'b00,0,0,"SW");

        // BEQ
        opcode = 7'b1100011;
        check_controls(0,0,0,0,0,2'b01,1,0,"BEQ");

        // JAL
        opcode = 7'b1101111;
        check_controls(1,0,0,0,0,2'b00,0,1,"JAL");

        // Unsupported opcode
        opcode = 7'b1111111;
        check_controls(0,0,0,0,0,2'b00,0,0,"Unsupported opcode");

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
