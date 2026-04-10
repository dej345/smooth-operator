// regs.sv - picoRISC v14 Register File
// Single 8-bit accumulator register
module regs #(parameter n = 8)
(
    input  logic clk,
    input  logic w,
    input  logic [n-1:0] Wdata,
    output logic [n-1:0] Rdata,
    output logic [n-1:0] outport
);

    logic [n-1:0] acc;

    always_ff @(posedge clk)
        if (w)
            acc <= Wdata;

    assign Rdata = acc;
    assign outport = acc;

endmodule