// regs.sv - picoRISC Register File
// 1 x 8-bit accumulator register
// w = write enable (opcode), clear = zero the accumulator
module regs #(parameter n = 8)
(
    input  logic clk,
    input  logic w,
    input  logic clear,
    input  logic [n-1:0] Wdata,
    output logic [n-1:0] Rdata
);

    logic [n-1:0] acc;

    always_ff @(posedge clk)
        if (clear)
            acc <= '0;
        else if (w)
            acc <= Wdata;

    assign Rdata = acc;

endmodule