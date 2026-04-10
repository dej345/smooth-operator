// tb_alu.sv - Testbench for add-only ALU
`timescale 1ns/1ps

module tb_alu;

    parameter n = 8;
    logic [n-1:0] a, b, result;

    alu #(.n(n)) DUT (.a(a), .b(b), .result(result));

    integer pass_count = 0;
    integer fail_count = 0;

    task automatic check(input logic [n-1:0] ea, eb, expected);
        a = ea; b = eb;
        #1;
        if (result === expected) begin
            $display("[PASS] %0d + %0d = %0d", $signed(ea), $signed(eb), $signed(result));
            pass_count++;
        end else begin
            $display("[FAIL] %0d + %0d = %0d (expected %0d)", $signed(ea), $signed(eb), $signed(result), $signed(expected));
            fail_count++;
        end
    endtask

    initial begin
        $display("=== ALU Testbench ===");

        // Basic addition
        check(8'd0,   8'd0,   8'd0);
        check(8'd1,   8'd1,   8'd2);
        check(8'd100, 8'd55,  8'd155);

        // Signed addition
        check(8'hFE, 8'h02, 8'h00);   // -2 + 2 = 0
        check(8'hFF, 8'h01, 8'h00);   // -1 + 1 = 0
        check(8'h80, 8'h01, 8'h81);   // -128 + 1 = -127

        // Overflow (ignored per spec)
        check(8'h7F, 8'h01, 8'h80);   // 127 + 1 wraps to -128
        check(8'hFF, 8'hFF, 8'hFE);   // -1 + -1 = -2

        // ROM address calc: SW + offset
        check(8'd100, 8'hFE, 8'd98);  // 100 + (-2) = 98
        check(8'd100, 8'hFF, 8'd99);  // 100 + (-1) = 99
        check(8'd100, 8'h00, 8'd100); // 100 + 0 = 100
        check(8'd100, 8'h01, 8'd101); // 100 + 1 = 101
        check(8'd100, 8'h02, 8'd102); // 100 + 2 = 102

        $display("Results: %0d passed, %0d failed", pass_count, fail_count);
        $finish;
    end

endmodule
