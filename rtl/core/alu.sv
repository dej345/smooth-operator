// alu.sv - picoRISC ALU

module alu #(parameter n = 8)
(
    input  logic [n-1:0] a, b,
    
    output logic [n-1:0] result
);

    // just an adder
    assign result = a + b;

endmodule