
`timescale 1ns/1ps

module data_memory_tb;

    logic clk;
    logic mem_read;
    logic mem_write;
    logic [31:0] address;
    logic [31:0] write_data;
    logic [31:0] read_data;

    integer pass_count;
    integer fail_count;

    data_memory #(.DEPTH(4)) uut (
        .clk(clk),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );

    always #5 clk = ~clk;

    task check_data(
        input [31:0] expected,
        input [8*30-1:0] test_name
    );
        begin
            #1;
            if (read_data === expected) begin
                $display("PASS: %0s | Data = %h",
                         test_name, read_data);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: %0s", test_name);
                $display("Expected = %h, Actual = %h",
                         expected, read_data);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("data_memory.vcd");
        $dumpvars(0, data_memory_tb);

        clk = 0;
        mem_read = 0;
        mem_write = 0;
        address = 0;
        write_data = 0;
        pass_count = 0;
        fail_count = 0;

        // Test 1: Write 25 to address 0
        @(negedge clk);
        address = 0;
        write_data = 32'd25;
        mem_write = 1;
        @(posedge clk);
        #1;
        mem_write = 0;

        // Test 2: Read address 0
        mem_read = 1;
        check_data(32'd25, "Read stored value 25");

        // Test 3: Write another value to address 4
        @(negedge clk);
        address = 4;
        write_data = 32'd100;
        mem_write = 1;
        @(posedge clk);
        #1;
        mem_write = 0;

        // Test 4: Read address 4
        mem_read = 1;
        check_data(32'd100, "Read stored value 100");

        // Test 5: Confirm address 0 is unchanged
        address = 0;
        check_data(32'd25, "Check first word unchanged");

        // Test 6: Read disabled
        mem_read = 0;
        check_data(32'd0, "Read disabled");

        // Test 7: Unaligned read
        address = 1;
        mem_read = 1;
        check_data(32'd0, "Unaligned read");

        // Test 8: Out-of-range read
        address = 16;
        check_data(32'd0, "Out of range read");

        $display("");
        $display("==========================");
        $display(" DATA MEMORY TEST SUMMARY");
        $display("==========================");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule
