`timescale 1ns/1ps

module regfile_tb;

    logic clk;
    logic reset;

    logic [4:0] rs1;
    logic [4:0] rs2;
    logic [4:0] rd;

    logic [31:0] write_data;
    logic reg_write;

    logic [31:0] read_data1;
    logic [31:0] read_data2;

    integer pass_count;
    integer fail_count;

    regfile uut (
        .clk(clk),
        .reset(reset),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .write_data(write_data),
        .reg_write(reg_write),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // Clock: 10 ns period
    always #5 clk = ~clk;

    // Task to check both read ports
    task check_read(
        input [31:0] expected1,
        input [31:0] expected2,
        input [8*40-1:0] test_name
    );
        begin
            #1;

            if ((read_data1 === expected1) &&
                (read_data2 === expected2)) begin
                $display("PASS: %0s", test_name);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("  Read1: Expected=%h Actual=%h",
                         expected1, read_data1);
                $display("  Read2: Expected=%h Actual=%h",
                         expected2, read_data2);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin

        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        clk = 0;
        reset = 1;
        rs1 = 0;
        rs2 = 0;
        rd = 0;
        write_data = 0;
        reg_write = 0;

        pass_count = 0;
        fail_count = 0;

        // Test 1: Reset
        repeat (2) @(negedge clk);
        reset = 0;

        rs1 = 5'd1;
        rs2 = 5'd2;
        check_read(32'd0, 32'd0, "Reset clears registers");

        // Test 2: Write 100 to x1
        @(negedge clk);
        rd = 5'd1;
        write_data = 32'd100;
        reg_write = 1;

        @(negedge clk);
        reg_write = 0;

        rs1 = 5'd1;
        rs2 = 5'd0;
        check_read(32'd100, 32'd0, "Write and read x1");

        // Test 3: Write 200 to x2
        @(negedge clk);
        rd = 5'd2;
        write_data = 32'd200;
        reg_write = 1;

        @(negedge clk);
        reg_write = 0;

        rs1 = 5'd1;
        rs2 = 5'd2;
        check_read(32'd100, 32'd200,
                   "Read two registers simultaneously");

        // Test 4: Attempt to write to x0
        @(negedge clk);
        rd = 5'd0;
        write_data = 32'd999;
        reg_write = 1;

        @(negedge clk);
        reg_write = 0;

        rs1 = 5'd0;
        rs2 = 5'd1;
        check_read(32'd0, 32'd100,
                   "x0 remains zero after attempted write");

        // Summary
        $display("");
        $display("==============================");
        $display("  REGISTER FILE TEST SUMMARY");
        $display("==============================");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("==============================");

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule