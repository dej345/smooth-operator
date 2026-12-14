// tb_decoder.sv - Testbench for picoRISC decoder (9-bit, 1-bit opcode)
`timescale 1ns/1ps

module tb_decoder;

    logic opcode;
    logic poll;
    logic handshake;
    logic PCabsbranch, clear;

    decoder DUT (.*);

    integer pass_count = 0;
    integer fail_count = 0;

    task automatic check(
        input logic op, input logic p, input logic hs,
        input logic exp_branch, exp_clear,
        input string desc
    );
        opcode = op; poll = p; handshake = hs;
        #1;
        if (PCabsbranch === exp_branch && clear === exp_clear) begin
            $display("[PASS] %s", desc);
            pass_count++;
        end else begin
            $display("[FAIL] %s: branch=%b clear=%b (exp %b %b)",
                     desc, PCabsbranch, clear, exp_branch, exp_clear);
            fail_count++;
        end
    endtask

    initial begin
        $display("=== Decoder Testbench (9-bit ISA) ===");

        // MACW: no branch, no clear regardless of poll or handshake
        check(1'b1, 1'b0, 1'b0, 0, 0, "MACW, poll=0, SW8=0");
        check(1'b1, 1'b0, 1'b1, 0, 0, "MACW, poll=0, SW8=1");
        check(1'b1, 1'b1, 1'b0, 0, 0, "MACW, poll=1, SW8=0");
        check(1'b1, 1'b1, 1'b1, 0, 0, "MACW, poll=1, SW8=1");

        // BRANCH poll=0, SW8=0: branch taken, clear asserted
        check(1'b0, 1'b0, 1'b0, 1, 1, "BRANCH poll=0, SW8=0 (branch+clear)");

        // BRANCH poll=0, SW8=1: no branch, clear still asserted
        check(1'b0, 1'b0, 1'b1, 0, 1, "BRANCH poll=0, SW8=1 (no branch, clear)");

        // BRANCH poll=1, SW8=1: branch taken, no clear
        check(1'b0, 1'b1, 1'b1, 1, 0, "BRANCH poll=1, SW8=1 (branch, no clear)");

        // BRANCH poll=1, SW8=0: no branch, no clear
        check(1'b0, 1'b1, 1'b0, 0, 0, "BRANCH poll=1, SW8=0 (no branch, no clear)");

        $display("=== Results: %0d passed, %0d failed ===", pass_count, fail_count);
        $finish;
    end

endmodule