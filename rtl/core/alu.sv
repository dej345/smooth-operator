// alu.sv - picoRISC ALU
`include "alucodes.sv"

module alu #(parameter n = 8)
(
    input  logic [n-1:0] a, b,
    input  logic [2:0] func,
    output logic [n-1:0] result,
    output logic zero_flag
);

    // create an n-bit adder 
    // and then build the ALU around the adder
    logic[n-1:0] ar, b1; // temp signals
    always_comb
    begin
    if(func == `ALU_SUB)
        b1 = ~b + 1'b1; // 2's complement subtrahend
    else b1 = b;

    ar = a + b1; // n-bit adder
    end // always_comb

    always_comb begin
        case (func)
            `ALU_PASS_A: result = a;
            `ALU_PASS_B: result = b;
            `ALU_ADD:    result = ar;
            `ALU_SUB:    result = ar;
            default:     result = a;
        endcase
    end

    assign zero_flag = (result == {n{1'b0}});

endmodule
