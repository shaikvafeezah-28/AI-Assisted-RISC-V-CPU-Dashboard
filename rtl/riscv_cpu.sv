
module riscv_cpu #(
    parameter IMEM_DEPTH = 256,
    parameter DMEM_DEPTH = 256,
    parameter IMEM_FILE = "dashboard_program.hex"
) (
    input logic clk,
    input logic reset
);

    logic [31:0] pc_out, next_pc;
    logic [31:0] instruction, immediate;
    logic [31:0] read_data1, read_data2;
    logic [31:0] alu_b, alu_result;
    logic [31:0] mem_read_data, writeback_data;
    logic [31:0] pc_plus4;

    logic [4:0] rs1, rs2, rd;
    logic [2:0] funct3;
    logic funct7_bit30;
    logic [6:0] opcode;

    logic reg_write, mem_read, mem_write;
    logic mem_to_reg, alu_src;
    logic [1:0] alu_op;
    logic branch, jump;
    logic [3:0] alu_control_out;
    logic zero;
    logic branch_taken;

    // RISC-V M Extension Detection
    logic is_m_extension;

    assign is_m_extension =
        (opcode == 7'b0110011) &&
        (instruction[31:25] == 7'b0000001);

    // Program Counter
    pc pc_unit (
        .clk(clk),
        .reset(reset),
        .pc_enable(1'b1),
        .next_pc(next_pc),
        .pc_out(pc_out)
    );

    assign pc_plus4 = pc_out + 32'd4;

    // Instruction Memory
    instruction_memory #(
        .DEPTH(IMEM_DEPTH),
        .INIT_FILE(IMEM_FILE)
    ) imem (
        .address(pc_out),
        .instruction(instruction)
    );

    // Instruction Fields
    instruction_fields fields (
        .instruction(instruction),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .funct3(funct3),
        .funct7_bit30(funct7_bit30),
        .opcode(opcode)
    );

    // Control Unit
    control_unit control (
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

    // Immediate Generator
    immgen immediate_unit (
        .instruction(instruction),
        .immediate(immediate)
    );

    // Register File
    regfile register_file (
        .clk(clk),
        .reset(reset),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .write_data(writeback_data),
        .reg_write(reg_write),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // ALU Input Selection
    assign alu_b = alu_src ? immediate : read_data2;

    // ALU Control
    alu_control alu_control_unit (
        .alu_op(alu_op),
        .funct3(funct3),
        .funct7_bit30(
            (opcode == 7'b0110011) ? funct7_bit30 : 1'b0
        ),
        .is_m_extension(is_m_extension),
        .alu_control_out(alu_control_out)
    );

    // ALU
    alu32 alu_unit (
        .a(read_data1),
        .b(alu_b),
        .alu_control(alu_control_out),
        .result(alu_result),
        .zero(zero)
    );

    // Data Memory
    data_memory #(
        .DEPTH(DMEM_DEPTH)
    ) dmem (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(alu_result),
        .write_data(read_data2),
        .read_data(mem_read_data)
    );

    // Writeback Selection
    always_comb begin
        writeback_data = alu_result;

        if (mem_to_reg)
            writeback_data = mem_read_data;

        if (jump)
            writeback_data = pc_plus4;
    end

    // Next PC Selection
    assign branch_taken = branch && zero;

    always_comb begin
        next_pc = pc_plus4;

        if (branch_taken)
            next_pc = pc_out + immediate;

        if (jump)
            next_pc = pc_out + immediate;
    end

endmodule
