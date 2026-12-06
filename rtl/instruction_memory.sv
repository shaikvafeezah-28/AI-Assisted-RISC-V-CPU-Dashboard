
module instruction_memory #(
    parameter DEPTH = 256,
    parameter INIT_FILE = ""
) (
    input  logic [31:0] address,
    output logic [31:0] instruction
);

    logic [31:0] memory [0:DEPTH-1];
    integer i;

    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            memory[i] = 32'h00000013; // NOP

        if (INIT_FILE != "")
            $readmemh(INIT_FILE, memory);
    end

    always @(*) begin
        if (address[1:0] != 2'b00)
            instruction = 32'h00000013;
        else if ((address >> 2) < DEPTH)
            instruction = memory[address[31:2]];
        else
            instruction = 32'h00000013;
    end

endmodule
