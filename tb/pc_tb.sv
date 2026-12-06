
`timescale 1ns/1ps

module pc_tb;

    logic clk;
    logic reset;
    logic pc_enable;
    logic [31:0] next_pc;
    logic [31:0] pc_out;

    integer pass_count;
    integer fail_count;

    pc uut (
        .clk(clk),
        .reset(reset),
        .pc_enable(pc_enable),
        .next_pc(next_pc),
        .pc_out(pc_out)
    );

    // Generate clock
    always #5 clk = ~clk;

    task check_pc(
        input [31:0] expected,
        input [8*30-1:0] test_name
    );
        begin
            #1;
            if (pc_out === expected) begin
                $display("PASS: %0s | PC = %h",
                         test_name, pc_out);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("Expected = %h, Actual = %h",
                         expected, pc_out);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("pc.vcd");
        $dumpvars(0, pc_tb);

        clk = 0;
        reset = 0;
        pc_enable = 0;
        next_pc = 0;
        pass_count = 0;
        fail_count = 0;

        // Test 1: Reset PC
        #2 reset = 1;
        #2;
        check_pc(32'h00000000, "Reset PC");

        // Release reset
        @(negedge clk);
        reset = 0;

        // Test 2: Update PC to 4
        next_pc = 32'h00000004;
        pc_enable = 1;
        @(posedge clk);
        #1;
        check_pc(32'h00000004, "PC update to 4");

        // Test 3: Update PC to 8
        next_pc = 32'h00000008;
        @(posedge clk);
        #1;
        check_pc(32'h00000008, "PC update to 8");

        // Test 4: Hold PC when disabled
        @(negedge clk);
        pc_enable = 0;
        next_pc = 32'h0000000C;
        @(posedge clk);
        #1;
        check_pc(32'h00000008, "PC hold when disabled");

        // Test 5: Jump to another address
        @(negedge clk);
        pc_enable = 1;
        next_pc = 32'h00000100;
        @(posedge clk);
        #1;
        check_pc(32'h00000100, "Jump address update");

        $display("");
        $display("========================");
        $display(" PC TEST SUMMARY");
        $display("========================");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);

        if (fail_count == 0)
            $display("ALL TESTS PASSED!");
        else
            $display("SOME TESTS FAILED!");

        $finish;
    end

endmodule
