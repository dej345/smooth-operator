// tb_multiplier.sv - Testbench for signed 8x8 multiplier
`timescale 1ns/1ps

module tb_multiplier;

    logic signed [7:0] a, b;
    logic signed [15:0] out;

    signed_mult DUT (.a(a), .b(b), .out(out));

    integer pass_count = 0;
    integer fail_count = 0;

    task automatic check(input logic signed [7:0] ea, eb);
        logic signed [15:0] expected;
        logic signed [7:0] extracted;
        a = ea; b = eb;
        #1;
        expected = ea * eb;
        extracted = out[14:7];
        if (out === expected) begin
            $display("[PASS] %0d * %0d = %0d, [14:7] = %0d", ea, eb, out, extracted);
            pass_count++;
        end else begin
            $display("[FAIL] %0d * %0d = %0d (expected %0d)", ea, eb, out, expected);
            fail_count++;
        end
    endtask

    initial begin
        $display("=== Multiplier Testbench ===");

        // Spec example: 17 * 26 = 442, [14:7] = 3
        check(8'd26,  8'd17);

        // Kernel values used in the design
        check(8'd26,  8'd4);   // K[0]
        check(8'd26,  8'd16);  // K[1]
        check(8'd26,  8'd22);  // K[2]

        // Negative sample
        check(-8'd50, 8'd4);
        check(-8'd50, 8'd16);
        check(-8'd50, 8'd22);

        // Edge cases
        check(8'd0,   8'd22);  // zero sample
        check(8'd127, 8'd22);  // max positive
        check(-8'd128,8'd22);  // max negative
        check(8'd1,   8'd1);
        check(-8'd1,  -8'd1);

        $display("Results: %0d passed, %0d failed", pass_count, fail_count);
        $finish;
    end

endmodule
