// tb_pc.sv - Testbench for program counter
`timescale 1ns/1ps

module tb_pc;

    parameter Psize = 3;
    parameter CLK_PERIOD = 20;

    logic clk, reset, PCincr, PCabsbranch;
    logic [Psize-1:0] Branchaddr, PCout;

    pc #(.Psize(Psize)) DUT (.*);

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task automatic check(input logic [Psize-1:0] expected, input string desc);
        @(negedge clk);
        if (PCout === expected) begin
            $display("[PASS] PC=%0d  %s", PCout, desc);
            pass_count++;
        end else begin
            $display("[FAIL] PC=%0d (expected %0d)  %s", PCout, expected, desc);
            fail_count++;
        end
    endtask

    initial begin
        $display("=== PC Testbench (Psize=%0d) ===", Psize);

        // Reset
        reset = 1; PCincr = 0; PCabsbranch = 0; Branchaddr = 0;
        @(posedge clk); #1;
        reset = 0;
        check(0, "after reset");

        // Increment 0 -> 1 -> 2 -> 3
        PCincr = 1;
        @(posedge clk); check(1, "increment to 1");
        @(posedge clk); check(2, "increment to 2");
        @(posedge clk); check(3, "increment to 3");

        // Absolute branch to 0
        PCincr = 0; PCabsbranch = 1; Branchaddr = 0;
        @(posedge clk); check(0, "abs branch to 0");

        // Resume incrementing
        PCincr = 1; PCabsbranch = 0;
        @(posedge clk); check(1, "increment to 1");

        // Branch to 6
        PCincr = 0; PCabsbranch = 1; Branchaddr = 6;
        @(posedge clk); check(6, "abs branch to 6");

        // Increment and wrap: 6 -> 7 -> 0
        PCincr = 1; PCabsbranch = 0;
        @(posedge clk); check(7, "increment to 7");
        @(posedge clk); check(0, "wrap to 0");

        // Hold (neither incr nor branch)
        PCincr = 0; PCabsbranch = 0;
        @(posedge clk); check(0, "hold at 0");

        $display("Results: %0d passed, %0d failed", pass_count, fail_count);
        $finish;
    end

endmodule
