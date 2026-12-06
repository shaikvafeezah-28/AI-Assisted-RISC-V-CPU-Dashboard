module uart_tx #(
    parameter CLKS_PER_BIT = 4
)(
    input  logic       clk,
    input  logic       reset,

    input  logic [7:0] data_in,
    input  logic       tx_start,

    output logic       tx,
    output logic       tx_busy
);

    logic [7:0] data_reg;

    integer clock_count;
    integer bit_index;

    typedef enum logic [1:0] {
        IDLE,
        START_BIT,
        DATA_BITS,
        STOP_BIT
    } state_t;

    state_t state;

    always_ff @(posedge clk) begin

        if (reset) begin

            tx          <= 1'b1;
            tx_busy     <= 1'b0;
            data_reg    <= 8'b0;
            clock_count <= 0;
            bit_index   <= 0;
            state       <= IDLE;

        end
        else begin

            case (state)

                IDLE: begin

                    tx <= 1'b1;
                    tx_busy <= 1'b0;
                    clock_count <= 0;
                    bit_index <= 0;

                    if (tx_start) begin
                        data_reg <= data_in;
                        tx_busy <= 1'b1;
                        state <= START_BIT;
                    end

                end

                START_BIT: begin

                    tx <= 1'b0;

                    if (clock_count == CLKS_PER_BIT - 1) begin
                        clock_count <= 0;
                        state <= DATA_BITS;
                    end
                    else begin
                        clock_count <= clock_count + 1;
                    end

                end

                DATA_BITS: begin

                    tx <= data_reg[bit_index];

                    if (clock_count == CLKS_PER_BIT - 1) begin

                        clock_count <= 0;

                        if (bit_index == 7) begin
                            bit_index <= 0;
                            state <= STOP_BIT;
                        end
                        else begin
                            bit_index <= bit_index + 1;
                        end

                    end
                    else begin
                        clock_count <= clock_count + 1;
                    end

                end

                STOP_BIT: begin

                    tx <= 1'b1;

                    if (clock_count == CLKS_PER_BIT - 1) begin
                        clock_count <= 0;
                        tx_busy <= 1'b0;
                        state <= IDLE;
                    end
                    else begin
                        clock_count <= clock_count + 1;
                    end

                end

                default: begin
                    state <= IDLE;
                    tx <= 1'b1;
                    tx_busy <= 1'b0;
                end

            endcase

        end

    end

endmodule