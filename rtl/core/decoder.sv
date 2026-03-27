// decoder.sv - picoRISC
`include "alucodes.sv"
`include "opcodes.sv"

module decoder (
    input  logic [3:0] opcode,
    input  logic       rs_is_zero,   // Rs == 0 (from register read)

    output logic       PCincr, PCrelbranch,
    output logic [1:0] ALUfunc,
    output logic       imm,
    output logic       w,
    output logic       mul_sel,
    output logic       rom_load
);

    always_comb begin
        PCincr      = 1'b1;
        PCrelbranch = 1'b0;
        ALUfunc     = `ALU_PASS_A;
        imm         = 1'b0;
        w           = 1'b0;
        mul_sel     = 1'b0;
        rom_load    = 1'b0;

        case (opcode)
            `OP_ADD: begin
                w = 1'b1;
                ALUfunc = `ALU_ADD;
            end

            `OP_LI: begin
                w = 1'b1;
                imm = 1'b1;
                ALUfunc = `ALU_PASS_B;
            end

            `OP_LW: begin
                w = 1'b1;
                imm = 1'b1;
                ALUfunc = `ALU_ADD;
                rom_load = 1'b1;
            end

            `OP_MUL: begin
                w = 1'b1;
                mul_sel = 1'b1;
            end

            `OP_BEQZ: begin
                if (rs_is_zero) begin
                    PCincr = 1'b0;
                    PCrelbranch = 1'b1;
                end
            end

            `OP_BNEZ: begin
                if (~rs_is_zero) begin
                    PCincr = 1'b0;
                    PCrelbranch = 1'b1;
                end
            end

            `OP_MOV: begin
                w = 1'b1;
                ALUfunc = `ALU_PASS_A;
            end

            default: ;
        endcase
    end

endmodule