// decoder.sv - picoRISC v13 decoder
`include "opcodes.sv"

module decoder (
    input  logic [1:0] opcode,
    input  logic       sw8,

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
            `OP_CLR: begin
                is_clr = 1'b1;
            end

            `OP_MACW: begin
                is_macw = 1'b1;
            end

            `OP_BEQZ: begin
                if (~sw8) begin
                    PCincr = 1'b0;
                    PCabsbranch = 1'b1;
                end
            end

            `OP_BNEZ: begin
                if (sw8) begin
                    PCincr = 1'b0;
                    PCabsbranch = 1'b1;
                end
            end
        endcase
    end

endmodule