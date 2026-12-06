
module alu_control (
    input  logic [1:0]  alu_op,
    input  logic [2:0]  funct3,
    input  logic        funct7_bit30,
    input  logic        is_m_extension,
    output logic [3:0]  alu_control_out
);

    always_comb begin

        case (alu_op)

            // Load and store: ADD
            2'b00:
                alu_control_out = 4'b0000;

            // Branch: SUB
            2'b01:
                alu_control_out = 4'b0001;

            // R-type and I-type arithmetic
            2'b10: begin

                if (is_m_extension) begin

                    case (funct3)

                        3'b000: alu_control_out = 4'b1010; // MUL
                        3'b100: alu_control_out = 4'b1011; // DIV
                        3'b110: alu_control_out = 4'b1100; // REM

                        default: alu_control_out = 4'b0000;

                    endcase

                end else begin

                    case (funct3)

                        3'b000: begin
                            if (funct7_bit30)
                                alu_control_out = 4'b0001; // SUB
                            else
                                alu_control_out = 4'b0000; // ADD
                        end

                        3'b111: alu_control_out = 4'b0010; // AND
                        3'b110: alu_control_out = 4'b0011; // OR
                        3'b100: alu_control_out = 4'b0100; // XOR
                        3'b001: alu_control_out = 4'b0101; // SLL

                        3'b101: begin
                            if (funct7_bit30)
                                alu_control_out = 4'b0111; // SRA
                            else
                                alu_control_out = 4'b0110; // SRL
                        end

                        3'b010: alu_control_out = 4'b1000; // SLT
                        3'b011: alu_control_out = 4'b1001; // SLTU

                        default: alu_control_out = 4'b0000;

                    endcase

                end
            end

            default:
                alu_control_out = 4'b0000;

        endcase
    end

endmodule
