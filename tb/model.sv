// model.sv - Reference model of the smoothing algorithm (mirrors prog/c/smooth.c)
// S[i] = sum_j (W[i-2+j] * K[j])[14:7], accumulated in 8 bits
`timescale 1ns/1ps

module model (
    input  logic [7:0] index,
    output logic [7:0] S
);

    logic [7:0] W [255:0];
    initial $readmemh("wave.hex", W);

    logic signed [7:0] K [0:4];
    initial begin
        K[0] = 4;  K[1] = 16;  K[2] = 22;  K[3] = 16;  K[4] = 4;
    end

    always_comb begin
        logic signed [15:0] product;
        S = 0;
        for (int j = 0; j < 5; j++) begin
            product = $signed(W[8'(index - 2 + j)]) * K[j];
            S += product[14:7];
        end
    end

endmodule
