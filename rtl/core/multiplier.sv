// signed multiplier
module signed_mult (
    input logic signed [7:0] a, b,
    output logic signed [15:0] out
    );

    assign out = a * b;

endmodule