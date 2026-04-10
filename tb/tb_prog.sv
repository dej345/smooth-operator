// tb_prog.sv - Testbench for program ROM
`timescale 1ns/1ps

module tb_prog;

    parameter Psize = 3;
    parameter Isize = 10;

    logic [Psize-1:0] address;
    logic [Isize-1:0] I;

    prog #(.Psize(Psize), .Isize(Isize)) DUT (.address(address), .I(I));

    // Expected program contents
    logic [Isize-1:0] expected [0:7];
    initial begin
        expected[0] = 10'h200;  // BEQZ 0
        expected[1] = 10'h1C4;  // MACW -2, 4
        expected[2] = 10'h1F0;  // MACW -1, 16
        expected[3] = 10'h116;  // MACW 0, 22
        expected[4] = 10'h130;  // MACW 1, 16
        expected[5] = 10'h144;  // MACW 2, 4
        expected[6] = 10'h306;  // BNEZ 6
        expected[7] = 10'h200;  // BEQZ 0
    end

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("=== Program ROM Testbench ===");

        for (int i = 0; i < 8; i++) begin
            address = i[Psize-1:0];
            #1;
            if (I === expected[i]) begin
                $display("[PASS] Addr %0d: 0x%03H", i, I);
                pass_count++;
            end else begin
                $display("[FAIL] Addr %0d: 0x%03H (expected 0x%03H)", i, I, expected[i]);
                fail_count++;
            end
        end

        $display("Results: %0d passed, %0d failed", pass_count, fail_count);
        $finish;
    end

endmodule
