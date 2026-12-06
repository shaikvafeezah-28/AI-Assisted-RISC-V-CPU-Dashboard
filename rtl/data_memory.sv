
module data_memory #(
    parameter DEPTH = 256
) (
    input  logic        clk,
    input  logic        mem_read,
    input  logic        mem_write,
    input  logic [31:0] address,
    input  logic [31:0] write_data,
    output logic [31:0] read_data
);

    logic [31:0] memory [0:DEPTH-1];

    integer i;

    initial begin
        for (i = 0; i < DEPTH; i = i + 1)
            memory[i] = 32'b0;
    end

    // Asynchronous read
    always @(*) begin
        if (mem_read && address[1:0] == 2'b00 &&
            (address >> 2) < DEPTH)
            read_data = memory[address >> 2];
        else
            read_data = 32'b0;
    end

    // Synchronous write
    always @(posedge clk) begin
        if (mem_write && address[1:0] == 2'b00 &&
            (address >> 2) < DEPTH)
            memory[address >> 2] <= write_data;
    end

endmodule
