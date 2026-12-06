
module instruction_fields (
    input  logic [31:0] instruction,

    output logic [4:0]  rs1,
    output logic [4:0]  rs2,
    output logic [4:0]  rd,
    output logic [2:0]  funct3,
    output logic        funct7_bit30,
    output logic [6:0]  opcode
);

    always @(*) begin
        rs1          = instruction[19:15];
        rs2          = instruction[24:20];
        rd           = instruction[11:7];
        funct3       = instruction[14:12];
        funct7_bit30 = instruction[30];
        opcode       = instruction[6:0];
    end

endmodule
