// alu.sv - picoRISC ALU
`include "alucodes.sv"

module alu #(parameter n = 8)
(
    input  logic [n-1:0] a, b,
    input  logic [1:0] func,
    output logic [n-1:0] result
);

    always_comb begin
        case (func)
            `ALU_PASS_A: result = a;
            `ALU_PASS_B: result = b;
            `ALU_ADD:    result = a + b;
            default:     result = a;
        endcase
    end

endmodule