// decoder.sv - picoRISC instruction decoder
`include "alucodes.sv"
`include "opcodes.sv"

module decoder (
    input  logic [3:0] opcode,
    input  logic       zero_flag,

    output logic       PCincr, PCrelbranch, PCabsjump,
    output logic [2:0] ALUfunc,
    output logic       imm,
    output logic       w,
    output logic       mul_sel,
    output logic       rom_load
);

    always_comb begin
        PCincr      = 1'b1;
        PCrelbranch = 1'b0;
        PCabsjump   = 1'b0;
        ALUfunc     = `ALU_PASS_A;
        imm         = 1'b0;
        w           = 1'b0;
        mul_sel     = 1'b0;
        rom_load    = 1'b0;

        case (opcode)
            `OP_NOP: ;

            `OP_ADD: begin
                w = 1'b1;
                ALUfunc = `ALU_ADD;
            end

            `OP_ADDI: begin
                w = 1'b1;
                imm = 1'b1;
                ALUfunc = `ALU_ADD;
            end

            `OP_SUB: begin
                w = 1'b1;
                ALUfunc = `ALU_SUB;
            end

            `OP_SUBI: begin
                w = 1'b1;
                imm = 1'b1;
                ALUfunc = `ALU_SUB;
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

            `OP_BEQ: begin
                ALUfunc = `ALU_SUB;
                if (zero_flag) begin
                    PCincr = 1'b0;
                    PCrelbranch = 1'b1;
                end
            end

            `OP_BNE: begin
                ALUfunc = `ALU_SUB;
                if (~zero_flag) begin
                    PCincr = 1'b0;
                    PCrelbranch = 1'b1;
                end
            end

            `OP_MOV: begin
                w = 1'b1;
                ALUfunc = `ALU_PASS_A;
            end

            `OP_J: begin
                PCincr = 1'b0;
                PCabsjump = 1'b1;
            end

            default: ;
        endcase
    end

endmodule
