`timescale 1ns/1ps

module fifo_tb;

    logic clk;
    logic reset;

    logic write_en;
    logic read_en;
    logic [7:0] data_in;

    logic [7:0] data_out;
    logic full;
    logic empty;

    integer pass_count;
    integer fail_count;

    fifo uut (
        .clk(clk),
        .reset(reset),
        .write_en(write_en),
        .read_en(read_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    // Clock: 10 ns period
    always #5 clk = ~clk;

    // Write one value
    task write_data(input [7:0] value);
        begin
            @(negedge clk);
            data_in = value;
            write_en = 1;

            @(negedge clk);
            write_en = 0;
        end
    endtask

    // Read and check one value
    task read_data(input [7:0] expected);
        begin
            @(negedge clk);
            read_en = 1;

            @(posedge clk);
            #1;

            if (data_out == expected) begin
                $display("PASS: Expected=%d Actual=%d",
                         expected, data_out);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: Expected=%d Actual=%d",
                         expected, data_out);
                fail_count = fail_count + 1;
            end

            @(negedge clk);
            read_en = 0;
        end
    endtask

    initial begin

        $dumpfile("fifo.vcd");
        $dumpvars(0, fifo_tb);

        clk = 0;
        reset = 1;
        write_en = 0;
        read_en = 0;
        data_in = 0;

        pass_count = 0;
        fail_count = 0;

        // Reset FIFO
        repeat (2) @(posedge clk);
        reset = 0;

        // -----------------------------
        // WRITE TEST
        // -----------------------------

        write_data(8'd10);
        write_data(8'd20);
        write_data(8'd30);

        // -----------------------------
        // READ TEST
        // -----------------------------

        read_data(8'd10);
        read_data(8'd20);
        read_data(8'd30);

        // -----------------------------
        // EMPTY TEST
        // -----------------------------

        #1;

        if (empty) begin
            $display("PASS: FIFO is EMPTY");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: FIFO should be EMPTY");
            fail_count = fail_count + 1;
        end

        // -----------------------------
        // FINAL SUMMARY
        // -----------------------------

        $display("");
        $display("==============================");
        $display("       FIFO TEST SUMMARY");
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