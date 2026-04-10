// decoder.sv - picoRISC
// BEQZ clears accumulator every cycle (acc is zero when MACW starts)
// BNEZ preserves accumulator (result stays on LEDs while polling)
`include "opcodes.sv"

module decoder (
    input  logic [1:0] opcode,
    input  logic       handshake,

    output logic       PCincr, PCabsbranch,
    output logic       is_clr,
    output logic       is_macw
);

    always_comb begin
        PCincr      = 1'b1;
        PCabsbranch = 1'b0;
        is_clr      = 1'b0;
        is_macw     = 1'b0;

        case (opcode)
            `OP_MACW: begin
                is_macw = 1'b1; // write to reg
            end

            `OP_BEQZ: begin
                is_clr = 1'b1;  // clear acc every cycle on BEQZ
                if (~handshake) begin
                    PCincr = 1'b0;
                    PCabsbranch = 1'b1;
                end
            end

            `OP_BNEZ: begin
                if (handshake) begin
                    PCincr = 1'b0;
                    PCabsbranch = 1'b1;
                end
            end

            default: ;
        endcase
    end

endmodule