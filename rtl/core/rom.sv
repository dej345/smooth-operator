// rom.sv - 256 x 8-bit ROM for noisy waveform
module rom #(parameter n = 8)
(
    input  logic [n-1:0] address,
    output logic [n-1:0] data
);

    logic [n-1:0] mem [255:0];

    initial begin
    `ifdef MODEL_SIM
        $readmemh("wave.hex", mem);
    `else
        $readmemh("../../prog/wave.hex", mem);
    `endif
    end

    always_comb
        data = mem[address];

endmodule
