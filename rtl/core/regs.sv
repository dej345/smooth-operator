// regs.sv - picoRISC Register File v5
// R0 = SW[7:0] (read-only)
// R1 = SW8      (read-only)
// R2 = sample   (GP, writable)
// R3 = kernel   (GP, writable)
// R4 = acc/LED  (GP, writable, drives LEDs)
module regs #(parameter n = 8)
(
    input  logic clk, w,
    input  logic [n-1:0] Wdata,
    input  logic [2:0] Raddr1,    // Rs
    input  logic [2:0] Raddr2,    // Rd / write addr
    output logic [n-1:0] Rdata1,
    output logic [n-1:0] Rdata2,
    input  logic [n-1:0] sw,
    input  logic sw8,
    output logic [n-1:0] outport
);

    logic [n-1:0] gpr [4:0];

    // Write: prevent writes to R0 (SW input), R1 (SW8 input)
    always_ff @(posedge clk)
        if (w && Raddr2 > 3'd1)
            gpr[Raddr2] <= Wdata;

    // Read port 1 (Rs)
    always_comb
        case (Raddr1)
            3'd0:    Rdata1 = sw;
            3'd1:    Rdata1 = {{(n-1){1'b0}}, sw8};
            default: Rdata1 = gpr[Raddr1];
        endcase

    // Read port 2 (Rd)
    always_comb
        case (Raddr2)
            3'd0:    Rdata2 = sw;
            3'd1:    Rdata2 = {{(n-1){1'b0}}, sw8};
            default: Rdata2 = gpr[Raddr2];
        endcase

    // R4 drives LEDs
    assign outport = gpr[4];

endmodule