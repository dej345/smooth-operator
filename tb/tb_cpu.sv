// tb_cpu.sv - Self-checking testbench for picoRISC
// Computes expected convolution from wave.hex at runtime
// so it works with ANY wave.hex file
`timescale 1ns/1ps

module tb_cpu;

    parameter n = 8;
    parameter CLK_PERIOD = 20;

    logic clk;
    logic [9:0] SW;
    logic [7:0] LED;

    // Instantiate picoMIPS (no clock divider)
    picoMIPS #(.n(n)) DUT (
        .clk(clk),
        .SW(SW),
        .LED(LED)
    );

    // Clock
    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    // ---------------------------------------------------------------
    // Load wave.hex into a local copy for reference calculation
    // ---------------------------------------------------------------
    logic [7:0] wave_ref [255:0];
    initial $readmemh("wave.hex", wave_ref);

    // Kernel values
    logic signed [7:0] K [0:4];
    initial begin
        K[0] = 4;
        K[1] = 16;
        K[2] = 22;
        K[3] = 16;
        K[4] = 4;
    end

    // ---------------------------------------------------------------
    // Reference convolution function
    // Matches hardware: signed 8x8 multiply, extract bits [14:7],
    // then sum as 8-bit values
    // ---------------------------------------------------------------
    function automatic logic [7:0] compute_expected(input logic [7:0] idx);
        logic signed [7:0]  w_sample;
        logic signed [7:0]  k_val;
        logic signed [15:0] product;
        logic signed [7:0]  extracted;
        logic signed [7:0]  acc;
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

    // Test tracking
    integer pass_count = 0;
    integer fail_count = 0;

    // ---------------------------------------------------------------
    // Task: apply one convolution test
    // ---------------------------------------------------------------
    task automatic test_index(input logic [7:0] index);
        logic [7:0] expected;
        expected = compute_expected(index);

        // Set index, SW8=0, SW9=1 (not reset)
        SW = {1'b1, 1'b0, index};
        repeat (5) @(posedge clk);

        // Assert SW8
        SW[8] = 1'b1;

        // Wait for computation (25 instructions + margin)
        repeat (30) @(posedge clk);

        // Check
        if (LED === expected) begin
            $display("[PASS] Index=%0d (0x%02H): LED=0x%02H, Expected=0x%02H",
                     index, index, LED, expected);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Index=%0d (0x%02H): LED=0x%02H, Expected=0x%02H",
                     index, index, LED, expected);
            fail_count = fail_count + 1;
        end

        // Deassert SW8
        SW[8] = 1'b0;
        repeat (5) @(posedge clk);
    endtask

    // ---------------------------------------------------------------
    // Main test sequence
    // ---------------------------------------------------------------
    initial begin
        $display("============================================");
        $display("  picoRISC Gaussian Convolution Testbench");
        $display("  Kernel: K = [4, 16, 22, 16, 4]");
        $display("  (expected values computed from wave.hex)");
        $display("============================================");

        // Reset
        SW = 10'b0;
        repeat (5) @(posedge clk);
        SW[9] = 1'b1;
        repeat (3) @(posedge clk);

        // Test several indices across the waveform
        test_index(8'd10);
        test_index(8'd50);
        test_index(8'd100);
        test_index(8'd128);
        test_index(8'd200);

        // Summary
        $display("============================================");
        $display("  Results: %0d passed, %0d failed", pass_count, fail_count);
        if (fail_count == 0)
            $display("  ALL TESTS PASSED");
        else
            $display("  SOME TESTS FAILED");
        $display("============================================");

        $finish;
    end

    // Waveform dump
    initial begin
        $dumpfile("tb_cpu.vcd");
        $dumpvars(0, tb_cpu);
    end

endmodule