module fifo #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH = 8
)(
    input  logic                  clk,
    input  logic                  reset,

    input  logic                  write_en,
    input  logic                  read_en,
    input  logic [DATA_WIDTH-1:0] data_in,

    output logic [DATA_WIDTH-1:0] data_out,
    output logic                  full,
    output logic                  empty
);

    logic [DATA_WIDTH-1:0] memory [0:DEPTH-1];

    logic [$clog2(DEPTH)-1:0] write_ptr;
    logic [$clog2(DEPTH)-1:0] read_ptr;

    logic [$clog2(DEPTH+1)-1:0] count;

    always_ff @(posedge clk) begin

        if (reset) begin

            write_ptr <= 0;
            read_ptr  <= 0;
            count     <= 0;
            data_out  <= 0;

        end
        else begin

            // Write operation
            if (write_en && !full) begin
                memory[write_ptr] <= data_in;
                write_ptr <= write_ptr + 1'b1;
            end

            // Read operation
            if (read_en && !empty) begin
                data_out <= memory[read_ptr];
                read_ptr <= read_ptr + 1'b1;
            end

            // Update count
            case ({write_en && !full, read_en && !empty})

                2'b10:
                    count <= count + 1'b1;

                2'b01:
                    count <= count - 1'b1;

                default:
                    count <= count;

            endcase

        end

    end

    assign full  = (count == DEPTH);
    assign empty = (count == 0);

endmodule