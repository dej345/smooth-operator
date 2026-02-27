//---------------------------------------------------------
// File Name   : decoder.sv
// Function    : picoMIPS instruction decoder 
//---------------------------------------------------------

`include "alucodes.sv"
`include "opcodes.sv"
//---------------------------------------------------------
module decoder(
    input logic [5:0] opcode,
    input [3:0] flags,
    output logic PCincr, PCabsbranch, PCrelbranch,
    output logic [2:0] ALUfunc,
    output logic imm,
    output logic w,
    output logic memread,
    output logic memwrite,
    output logic memtoreg,
    output logic mul_sel,
    output logic swin
);

    logic takeBranch;
    always_comb 
    begin
        // defaults
        PCincr = 1'b1;
        PCabsbranch = 1'b0; PCrelbranch = 1'b0;
        ALUfunc = opcode[2:0];
        imm = 1'b0; w = 1'b0;
        takeBranch = 1'b0;
        memread = 1'b0; memwrite = 1'b0; memtoreg = 1'b0;
        mul_sel = 1'b0; swin = 1'b0;

        case(opcode)
            `NOP: ;
            `ADD, `SUB:  w = 1'b1;
            `ADDI, `SUBI: begin w = 1'b1; imm = 1'b1; end

            `LW: begin
                w = 1'b1;
                imm = 1'b1;
                memread = 1'b1;
                memtoreg = 1'b1;
                ALUfunc = `RADD;
            end

            `SW: begin
                imm = 1'b1;
                memwrite = 1'b1;
                ALUfunc = `RADD;
            end

            `MUL: begin
                w = 1'b1;
                mul_sel = 1'b1;
            end

            `LI: begin
                w = 1'b1;
                imm = 1'b1;
                ALUfunc = `RB;
            end

            // branches
            `BEQ: takeBranch = flags[1];   // Z==1
            `BNE: takeBranch = ~flags[1];  // Z==0
            `BGE: takeBranch = ~flags[2];  // N==0
            `BLO: takeBranch = flags[0];   // C==1
            default: ;
        endcase

        if (takeBranch) 
        begin
            PCincr = 1'b0;
            PCrelbranch = 1'b1;
        end
    end
endmodule