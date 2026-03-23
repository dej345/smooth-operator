// regs.sv - picoRISC Register File
// 8 x 8-bit: R0=0, R1=SW[7:0], R2=SW8, R3-R6=GP, R7=LED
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

    logic [n-1:0] gpr [7:0];

    // write process, dest reg is Raddr2
    // prevent writes to %0 (hardwired zero), %1 (SW input), %2 (SW8 input)
    always_ff @ (posedge clk)
    begin
        if (w && Raddr2 != 3'd0 && Raddr2 != 3'd1 && Raddr2 != 3'd2)
            gpr[Raddr2] <= Wdata;
    end

    // read process
    always_comb
        case (Raddr1)
            3'd0:    Rdata1 = {n{1'b0}};
            3'd1:    Rdata1 = sw;
            3'd2:    Rdata1 = {{(n-1){1'b0}}, sw8};
            default: Rdata1 = gpr[Raddr1];
        endcase

    always_comb
        case (Raddr2)
            3'd0:    Rdata2 = {n{1'b0}};
            3'd1:    Rdata2 = sw;
            3'd2:    Rdata2 = {{(n-1){1'b0}}, sw8};
            default: Rdata2 = gpr[Raddr2];
        endcase
        
    // dedicated output: register %7 always drives LEDs
    assign outport = gpr[7];

endmodule
