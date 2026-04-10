// tb_rom.sv - Testbench for waveform ROM
`timescale 1ns/1ps

module tb_rom;

    parameter n = 8;

    logic [n-1:0] address, data;

    rom #(.n(n)) DUT (.address(address), .data(data));

    // Load reference copy
    logic [7:0] wave_ref [255:0];
    initial $readmemh("wave.hex", wave_ref);

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("=== Waveform ROM Testbench ===");

        // Check every address
        for (int i = 0; i < 256; i++) begin
            address = i[7:0];
            #1;
            if (data === wave_ref[i]) begin
                pass_count++;
            end else begin
                $display("[FAIL] Addr %0d: 0x%02H (expected 0x%02H)", i, data, wave_ref[i]);
                fail_count++;
            end
        end

        if (fail_count == 0)
            $display("[PASS] All 256 entries match");
        else
            $display("%0d entries failed", fail_count);

        // Spot check specific values from wave.hex
        $display("Spot checks:");
        address = 8'd0;  #1; $display("  W[0]   = 0x%02H (signed %0d)", data, $signed(data));
        address = 8'd10; #1; $display("  W[10]  = 0x%02H (signed %0d)", data, $signed(data));
        address = 8'd128;#1; $display("  W[128] = 0x%02H (signed %0d)", data, $signed(data));
        address = 8'd255;#1; $display("  W[255] = 0x%02H (signed %0d)", data, $signed(data));

        $display("Results: %0d passed, %0d failed", pass_count, fail_count);
        $finish;
    end

endmodule
