// tb_cpu.sv - Self-checking testbench for picoRISC v9
`timescale 1ns/1ps

module tb_cpu;

    parameter n = 8;
    parameter CLK_PERIOD = 20;

    logic clk;
    logic [9:0] SW;
    logic [7:0] LED;

    picoMIPS #(.n(n)) DUT (
        .clk(clk),
        .SW(SW),
        .LED(LED)
    );

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    // Load wave.hex for reference
    logic [7:0] wave_ref [255:0];
    initial $readmemh("wave.hex", wave_ref);

    // Kernel values: K = [4, 16, 22, 16, 4]
    logic signed [7:0] K [0:4];
    initial begin
        K[0] = 4;  K[1] = 16;  K[2] = 22;  K[3] = 16;  K[4] = 4;
    end

    function automatic logic [7:0] compute_expected(input logic [7:0] idx);
        logic signed [7:0]  w_sample, k_val, extracted, acc;
        logic signed [15:0] product;
        integer j;
    begin
        acc = 0;
        for (j = 0; j < 5; j = j + 1) begin
            w_sample = wave_ref[idx - 2 + j];
            k_val    = K[j];
            product  = w_sample * k_val;
            extracted = product[14:7];
            acc = acc + extracted;
        end
        compute_expected = acc;
    end
    endfunction

    integer pass_count = 0;
    integer fail_count = 0;

    task automatic test_index(input logic [7:0] index);
        logic [7:0] expected;
        expected = compute_expected(index);

        SW = {1'b1, 1'b0, index};
        repeat (5) @(posedge clk);

        SW[8] = 1'b1;
        // 19 instructions, ~25 clocks is plenty
        repeat (25) @(posedge clk);

        if (LED === expected) begin
            $display("[PASS] Index=%0d (0x%02H): LED=0x%02H, Expected=0x%02H",
                     index, index, LED, expected);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Index=%0d (0x%02H): LED=0x%02H, Expected=0x%02H",
                     index, index, LED, expected);
            fail_count = fail_count + 1;
        end

        SW[8] = 1'b0;
        repeat (5) @(posedge clk);
    endtask

    initial begin
        $display("============================================");
        $display("  picoRISC v9 Testbench");
        $display("  10-bit ISA, MULI, 2 registers");
        $display("  Kernel: K = [4, 16, 22, 16, 4]");
        $display("============================================");

        SW = 10'b0;
        repeat (5) @(posedge clk);
        SW[9] = 1'b1;
        repeat (3) @(posedge clk);

        test_index(8'd2);
        test_index(8'd10);
        test_index(8'd50);
        test_index(8'd100);
        test_index(8'd128);
        test_index(8'd200);
        test_index(8'd253);

        $display("============================================");
        $display("  Results: %0d passed, %0d failed", pass_count, fail_count);
        if (fail_count == 0)
            $display("  ALL TESTS PASSED");
        else
            $display("  SOME TESTS FAILED");
        $display("============================================");

        $finish;
    end

    initial begin
        $dumpfile("tb_cpu.vcd");
        $dumpvars(0, tb_cpu);
    end

endmodule
