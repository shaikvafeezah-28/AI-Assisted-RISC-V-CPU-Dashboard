
module control_unit (
    input  logic [6:0] opcode,

    output logic       reg_write,
    output logic       mem_read,
    output logic       mem_write,
    output logic       mem_to_reg,
    output logic       alu_src,
    output logic [1:0] alu_op,
    output logic       branch,
    output logic       jump
);

    always @(*) begin
        // Safe default values
        reg_write = 0;
        mem_read  = 0;
        mem_write = 0;
        mem_to_reg = 0;
        alu_src   = 0;
        alu_op    = 2'b00;
        branch    = 0;
        jump      = 0;

        case (opcode)

            // R-type instructions
            7'b0110011: begin
                reg_write = 1;
                alu_op = 2'b10;
            end

            // ADDI
            7'b0010011: begin
                reg_write = 1;
                alu_src = 1;
                alu_op = 2'b10;
            end

            // LW
            7'b0000011: begin
                reg_write = 1;
                mem_read = 1;
                mem_to_reg = 1;
                alu_src = 1;
                alu_op = 2'b00;
            end

            // SW
            7'b0100011: begin
                mem_write = 1;
                alu_src = 1;
                alu_op = 2'b00;
            end

            // BEQ
            7'b1100011: begin
                branch = 1;
                alu_op = 2'b01;
            end

            // JAL
            7'b1101111: begin
                reg_write = 1;
                jump = 1;
            end

            default: begin
                // Keep all controls disabled
            end

        endcase
    end

endmodule
