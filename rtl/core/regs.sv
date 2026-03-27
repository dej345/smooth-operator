// regs.sv - picoRISC v7 Register File
// Only 3 GP registers addressed by 2 bits:
//   00 = R2 (sample/temp)
//   01 = R3 (kernel/temp)
//   10 = R4 (acc/LED output)
// R0(SW) and R1(SW8) are hardwired in the CPU datapath, not here.
module regs #(parameter n = 8)
(
    input  logic clk, w,
    input  logic [n-1:0] Wdata,
    input  logic [1:0] Raddr1,    // Rs (2-bit)
    input  logic [1:0] Raddr2,    // Rd (2-bit)
    output logic [n-1:0] Rdata1,
    output logic [n-1:0] Rdata2,
    output logic [n-1:0] outport
);

    logic [n-1:0] gpr [2:0]; // R2=gpr[0], R3=gpr[1], R4=gpr[2]

    // Write
    always_ff @(posedge clk)
        if (w)
            gpr[Raddr2] <= Wdata;

    // Read port 1 (Rs)
    assign Rdata1 = gpr[Raddr1];

    // Read port 2 (Rd)
    assign Rdata2 = gpr[Raddr2];

    // R4 = gpr[2] drives LEDs
    assign outport = gpr[2];

endmodule