// tb_decoder.sv - Testbench for picoRISC decoder
`timescale 1ns/1ps

module tb_decoder;

    logic [1:0] opcode;
    logic       handshake;
    logic       PCincr, PCabsbranch, is_clr, is_macw;

    decoder DUT (.*);

    integer pass_count = 0;
    integer fail_count = 0;

    task automatic check(
        input logic [1:0] op, input logic hs,
        input logic exp_incr, exp_branch, exp_clr, exp_macw,
        input string desc
    );
        opcode = op; handshake = hs;
        #1;
        if (PCincr === exp_incr && PCabsbranch === exp_branch &&
            is_clr === exp_clr && is_macw === exp_macw) begin
            $display("[PASS] %s", desc);
            pass_count++;
        end else begin
            $display("[FAIL] %s: incr=%b branch=%b clr=%b macw=%b (exp %b %b %b %b)",
                     desc, PCincr, PCabsbranch, is_clr, is_macw,
                     exp_incr, exp_branch, exp_clr, exp_macw);
            fail_count++;
        end
    endtask

    initial begin
        $display("=== Decoder Testbench ===");

        // MACW: always increment, write acc
        check(2'b01, 1'b0, 1, 0, 0, 1, "MACW, SW8=0");
        check(2'b01, 1'b1, 1, 0, 0, 1, "MACW, SW8=1");

        // BEQZ with SW8=0: branch taken, clear acc
        check(2'b10, 1'b0, 0, 1, 1, 0, "BEQZ, SW8=0 (branch+clr)");

        // BEQZ with SW8=1: no branch, but still clears acc, increment
        check(2'b10, 1'b1, 1, 0, 1, 0, "BEQZ, SW8=1 (no branch, clr)");

        // BNEZ with SW8=1: branch taken, preserve acc
        check(2'b11, 1'b1, 0, 1, 0, 0, "BNEZ, SW8=1 (branch)");

        // BNEZ with SW8=0: no branch, increment, preserve acc
        check(2'b11, 1'b0, 1, 0, 0, 0, "BNEZ, SW8=0 (no branch)");

        // Unused opcode 00
        check(2'b00, 1'b0, 1, 0, 0, 0, "Opcode 00 (default)");

        $display("Results: %0d passed, %0d failed", pass_count, fail_count);
        $finish;
    end

endmodule
