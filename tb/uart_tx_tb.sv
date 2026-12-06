`timescale 1ns/1ps

module uart_tx_tb;

    logic clk;
    logic reset;

    logic [7:0] data_in;
    logic tx_start;

    logic tx;
    logic tx_busy;

    integer pass_count;
    integer fail_count;
    integer i;

    uart_tx #(
        .CLKS_PER_BIT(4)
    ) uut (
        .clk(clk),
        .reset(reset),
        .data_in(data_in),
        .tx_start(tx_start),
        .tx(tx),
        .tx_busy(tx_busy)
    );

    // 10 ns clock period
    always #5 clk = ~clk;

    // Check a UART bit at its center
    task check_bit(
        input logic expected,
        input integer bit_number
    );
        begin
            // Wait half a UART bit = 20 ns
            #20;

            if (tx == expected) begin
                $display("PASS: Bit %0d = %b", bit_number, tx);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: Bit %0d = %b, Expected = %b",
                         bit_number, tx, expected);
                fail_count = fail_count + 1;
            end

            // Wait remaining half of UART bit
            #20;
        end
    endtask

    initial begin

        // Waveform
        $dumpfile("uart_tx.vcd");
        $dumpvars(0, uart_tx_tb);

        clk = 0;
        reset = 1;
        data_in = 8'h00;
        tx_start = 0;

        pass_count = 0;
        fail_count = 0;

        // Reset
        repeat (2) @(posedge clk);
        reset = 0;

        // Send 8'hAA = 10101010
        @(negedge clk);
        data_in = 8'hAA;
        tx_start = 1;

        @(negedge clk);
        tx_start = 0;

        // TX should become busy
        #1;

        if (tx_busy) begin
            $display("PASS: TX BUSY");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: TX did not become BUSY");
            fail_count = fail_count + 1;
        end

        // START BIT
        check_bit(1'b0, 0);

        // DATA BITS - LSB FIRST
        check_bit(1'b0, 1);
        check_bit(1'b1, 2);
        check_bit(1'b0, 3);
        check_bit(1'b1, 4);
        check_bit(1'b0, 5);
        check_bit(1'b1, 6);
        check_bit(1'b0, 7);
        check_bit(1'b1, 8);

        // STOP BIT
        check_bit(1'b1, 9);

        // TX should finish
        #1;

        if (!tx_busy) begin
            $display("PASS: TX returned to IDLE");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: TX is still BUSY");
            fail_count = fail_count + 1;
        end

        // Final summary
        $display("");
        $display("==============================");
        $display("    UART TX BIT TEST SUMMARY");
        $display("==============================");
        $display("PASS = %d", pass_count);
        $display("FAIL = %d", fail_count);
        $display("==============================");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;

    end

endmodule