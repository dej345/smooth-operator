// decoder.sv - picoRISC v7 decoder
// BEQZ/BNEZ always test SW8 (hardwired, not from register file)
`include "opcodes.sv"

module decoder (
    input  logic [2:0] opcode,
    input  logic       sw8,          // directly wired, not via register file

    output logic       PCincr, PCrelbranch,
    output logic       imm,          // immediate select for ALU input B
    output logic       w,            // register write enable
    output logic       mul_sel,      // select multiplier output
    output logic       rom_load      // select ROM output
);

    always_comb begin
        // defaults
        PCincr      = 1'b1;
        PCrelbranch = 1'b0;
        imm         = 1'b0;
        w           = 1'b0;
        mul_sel     = 1'b0;
        rom_load    = 1'b0;

        case (opcode)
            `OP_ADD: begin
                w = 1'b1;
            end

            `OP_ADDI: begin
                w = 1'b1;
                imm = 1'b1;
            end

            `OP_LW: begin
                w = 1'b1;
                imm = 1'b1;
                rom_load = 1'b1;
            end

            `OP_MUL: begin
                w = 1'b1;
                mul_sel = 1'b1;
            end

            `OP_BEQZ: begin
                if (~sw8) begin
                    PCincr = 1'b0;
                    PCrelbranch = 1'b1;
                end
            end

            `OP_BNEZ: begin
                if (sw8) begin
                    PCincr = 1'b0;
                    PCrelbranch = 1'b1;
                end
            end

            default: ;
        endcase
    end

endmodule