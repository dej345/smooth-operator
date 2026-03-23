// waverom.sv - 256 x 8-bit ROM for noisy waveform
module waverom #(parameter n = 8)
(
    input  logic [n-1:0] address,
    output logic [n-1:0] data
);

    logic [n-1:0] ROM [255:0];

    initial
        $readmemh("wave.hex", ROM);

    always_comb
        data = ROM[address];

endmodule
