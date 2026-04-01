// regs.sv - picoRISC v9 Register File
// 2 registers with 1-bit addressing:
//   0 = RA (temp)
//   1 = RB (accumulator/LED output)
module regs #(parameter n = 8)
(
    input  logic clk, w,
    input  logic [n-1:0] Wdata,
    input  logic Raddr1,          // Rs (1-bit)
    input  logic Raddr2,          // Rd (1-bit)
    output logic [n-1:0] Rdata1,
    output logic [n-1:0] Rdata2,
    output logic [n-1:0] outport
);

    logic [n-1:0] gpr [1:0]; // RA=gpr[0], RB=gpr[1]

    // Write
    always_ff @(posedge clk)
        if (w)
            gpr[Raddr2] <= Wdata;

    // Read port 1 (Rs)
    assign Rdata1 = gpr[Raddr1];

    // Read port 2 (Rd)
    assign Rdata2 = gpr[Raddr2];

    // RB = gpr[1] drives LEDs
    assign outport = gpr[1];

endmodule