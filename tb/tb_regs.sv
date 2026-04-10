// tb_regs.sv - Testbench for accumulator register
`timescale 1ns/1ps

module tb_regs;

    parameter n = 8;
    parameter CLK_PERIOD = 20;

    logic clk, w;
    logic [n-1:0] Wdata, Rdata;

    regs #(.n(n)) DUT (.clk(clk), .w(w), .Wdata(Wdata), .Rdata(Rdata));

    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task automatic check(input logic [n-1:0] expected, input string desc);
        @(negedge clk);
        if (Rdata === expected) begin
            $display("[PASS] acc=%0d  %s", $signed(Rdata), desc);
            pass_count++;
        end else begin
            $display("[FAIL] acc=%0d (expected %0d)  %s", $signed(Rdata), $signed(expected), desc);
            fail_count++;
        end
    endtask

    initial begin
        $display("=== Register (Accumulator) Testbench ===");

        // Write 0 (clear)
        w = 1; Wdata = 8'd0;
        @(posedge clk); check(8'd0, "write 0");

        // Write a value
        Wdata = 8'd42;
        @(posedge clk); check(8'd42, "write 42");

        // Write disabled, value holds
        w = 0; Wdata = 8'd99;
        @(posedge clk); check(8'd42, "hold (w=0)");

        // Write negative
        w = 1; Wdata = 8'hF0;
        @(posedge clk); check(8'hF0, "write -16");

        // Accumulation pattern (simulating what cpu does)
        Wdata = 8'd0;
        @(posedge clk); check(8'd0, "clear for MAC");

        Wdata = 8'd5;
        @(posedge clk); check(8'd5, "acc = 5");

        Wdata = 8'd5 + 8'd10;
        @(posedge clk); check(8'd15, "acc = 15");

        $display("Results: %0d passed, %0d failed", pass_count, fail_count);
        $finish;
    end

endmodule
