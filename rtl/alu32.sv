
module alu32 (
    input  logic [31:0] a,
    input  logic [31:0] b,
    input  logic [3:0]  alu_control,
    output logic [31:0] result,
    output logic        zero
);

    logic signed [31:0] signed_a;
    logic signed [31:0] signed_b;
    logic signed [63:0] multiply_result;

    always_comb begin

        signed_a = $signed(a);
        signed_b = $signed(b);
        multiply_result = signed_a * signed_b;

        case (alu_control)

            4'b0000: result = a + b;  // ADD
            4'b0001: result = a - b;  // SUB
            4'b0010: result = a & b;  // AND
            4'b0011: result = a | b;  // OR
            4'b0100: result = a ^ b;  // XOR
            4'b0101: result = a << b[4:0]; // SLL
            4'b0110: result = a >> b[4:0]; // SRL
            4'b0111: result = signed_a >>> b[4:0]; // SRA
            4'b1000: result = (signed_a < signed_b) ? 32'd1 : 32'd0; // SLT
            4'b1001: result = (a < b) ? 32'd1 : 32'd0; // SLTU

            4'b1010: result = multiply_result[31:0]; // MUL

            4'b1011: begin // DIV
                if (b == 32'b0)
                    result = 32'hFFFFFFFF;
                else if ((a == 32'h80000000) && (b == 32'hFFFFFFFF))
                    result = 32'h80000000;
                else
                    result = signed_a / signed_b;
            end

            4'b1100: begin // REM
                if (b == 32'b0)
                    result = a;
                else if ((a == 32'h80000000) && (b == 32'hFFFFFFFF))
                    result = 32'b0;
                else
                    result = signed_a % signed_b;
            end

            default: result = 32'b0;

        endcase
    end

    assign zero = (result == 32'b0);

endmodule
