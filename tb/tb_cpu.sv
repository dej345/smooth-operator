// tb_cpu.sv - Self-checking testbench for picoRISC
// Compares LED output against the reference model (model.sv) for every valid index 2..253
`timescale 1ns/1ps

module tb_cpu;

    parameter n = 8;
    parameter CLK_PERIOD = 20;

    logic clk;
    logic [9:0] SW;
    logic [7:0] LED;
    logic [7:0] expected;

    picoRISC #(.n(n)) DUT (
        .clk(clk),
        .SW(SW),
        .LED(LED)
    );

    model REF (
        .index(SW[7:0]),
        .S(expected)
    );

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task automatic test_index(input logic [7:0] index);
        SW = {1'b1, 1'b0, index};
        repeat (5) @(posedge clk);

        SW[8] = 1'b1;
        repeat (12) @(posedge clk);

        if (LED === expected) begin
            pass_count++;
        end else begin
            $display("[FAIL] Index=%0d (0x%02H): LED=0x%02H, Expected=0x%02H",
                     index, index, LED, expected);
            fail_count++;
        end

        SW[8] = 1'b0;
        repeat (5) @(posedge clk);
    endtask

    initial begin
        $display("============================================");
        $display("  picoRISC Testbench vs reference model");
        $display("  Kernel: K = [4, 16, 22, 16, 4], i = 2..253");
        $display("============================================");

        SW = 10'b0;
        repeat (5) @(posedge clk);
        SW[9] = 1'b1;
        repeat (3) @(posedge clk);

        for (int i = 2; i <= 253; i++)
            test_index(8'(i));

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
