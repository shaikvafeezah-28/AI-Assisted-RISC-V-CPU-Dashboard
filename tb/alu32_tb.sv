
`timescale 1ns/1ps

module alu32_tb;

    logic [31:0] a, b;
    logic [3:0] alu_control;
    logic [31:0] result;
    logic zero;

    integer pass_count;
    integer fail_count;

    alu32 uut (
        .a(a),
        .b(b),
        .alu_control(alu_control),
        .result(result),
        .zero(zero)
    );

    task check_result(
        input [31:0] expected,
        input [8*30-1:0] test_name
    );
        begin
            #1;
            if (result === expected) begin
                $display("PASS: %0s | Result = %h",
                         test_name, result);
                pass_count = pass_count + 1;
            end
            else begin
                $display("FAIL: %0s", test_name);
                $display("Expected = %h, Actual = %h",
                         expected, result);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("alu32.vcd");
        $dumpvars(0, alu32_tb);

        pass_count = 0;
        fail_count = 0;
        a = 0;
        b = 0;
        alu_control = 0;

        // 1. ADD
        a = 32'd10; b = 32'd5; alu_control = 4'b0000;
        check_result(32'd15, "ADD");

        // 2. SUB
        a = 32'd10; b = 32'd5; alu_control = 4'b0001;
        check_result(32'd5, "SUB");

        // 3. AND
        a = 32'hF0F0; b = 32'h0FF0; alu_control = 4'b0010;
        check_result(32'h00F0, "AND");

        // 4. OR
        a = 32'hF000; b = 32'h00F0; alu_control = 4'b0011;
        check_result(32'hF0F0, "OR");

        // 5. XOR
        a = 32'hAAAA; b = 32'hFFFF; alu_control = 4'b0100;
        check_result(32'h5555, "XOR");

        // 6. Shift left
        a = 32'd1; b = 32'd4; alu_control = 4'b0101;
        check_result(32'd16, "SLL");

        // 7. Logical shift right
        a = 32'd32; b = 32'd2; alu_control = 4'b0110;
        check_result(32'd8, "SRL");

        // 8. Arithmetic shift right
        a = 32'hFFFFFFF0; b = 32'd2; alu_control = 4'b0111;
        check_result(32'hFFFFFFFC, "SRA");

        // 9. Signed less than
        a = 32'hFFFFFFFF; b = 32'd1; alu_control = 4'b1000;
        check_result(32'd1, "SLT");

        // 10. Unsigned less than
        a = 32'd2; b = 32'd10; alu_control = 4'b1001;
        check_result(32'd1, "SLTU");

        // 11. Zero flag
        a = 32'd7; b = 32'd7; alu_control = 4'b0001;
        #1;
        if (zero === 1'b1) begin
            $display("PASS: Zero flag");
            pass_count = pass_count + 1;
        end
        else begin
            $display("FAIL: Zero flag");
            fail_count = fail_count + 1;
        end

        // 12. Unsupported operation
        a = 32'd10; b = 32'd5; alu_control = 4'b1111;
        check_result(32'd0, "Default operation");

        $display("");
        $display("========================");
        $display(" ALU32 TEST SUMMARY");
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
