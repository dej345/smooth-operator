//-----------------------------------------------------
// File Name : regs.sv
// Function : picoMIPS 32 x n registers, %0 == 0
//            %1 = hardwired to SW[7:0] (input switches)
//            %2 = hardwired to {7'b0, SW[8]} (handshake)
//            %7 output directly drives LEDs
//-----------------------------------------------------
module regs #(parameter n = 8) // n - data bus width
(input logic clk, w,
 input logic [n-1:0] Wdata,
 input logic [4:0] Raddr1, Raddr2,
 output logic [n-1:0] Rdata1, Rdata2,
 // hardwired inputs
 input logic [n-1:0] sw,      // SW[7:0]
 input logic sw8,              // SW[8]
 // dedicated output for LEDs
 output logic [n-1:0] outport_reg  // always outputs register %7
);

    logic [n-1:0] gpr [31:0];

    // write process, dest reg is Raddr2
    // prevent writes to %0 (hardwired zero), %1 (SW input), %2 (SW8 input)
    always_ff @ (posedge clk)
    begin
        if (w && Raddr2 != 5'd0 && Raddr2 != 5'd1 && Raddr2 != 5'd2)
            gpr[Raddr2] <= Wdata;
    end

    // read process
    always_comb
    begin
        // Rs (Raddr1)
        if (Raddr1 == 5'd0)
            Rdata1 = {n{1'b0}};            // %0 = 0
        else if (Raddr1 == 5'd1)
            Rdata1 = sw;                    // %1 = SW[7:0]
        else if (Raddr1 == 5'd2)
            Rdata1 = {{(n-1){1'b0}}, sw8}; // %2 = {0..0, SW8}
        else
            Rdata1 = gpr[Raddr1];

        // Rd (Raddr2)
        if (Raddr2 == 5'd0)
            Rdata2 = {n{1'b0}};
        else if (Raddr2 == 5'd1)
            Rdata2 = sw;
        else if (Raddr2 == 5'd2)
            Rdata2 = {{(n-1){1'b0}}, sw8};
        else
            Rdata2 = gpr[Raddr2];
    end

    // dedicated output: register %7 always drives LEDs
    assign outport_reg = gpr[7];

endmodule // module regs