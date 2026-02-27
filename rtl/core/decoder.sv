//---------------------------------------------------------
// File Name   : decoder.sv
// Function    : picoMIPS instruction decoder 
// Author: tjk
// ver 2:  // NOP, ADD, ADDI, and branches
// Last revised: 26 Oct 2012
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
    output logic memread,      // load from data memory
    output logic memwrite,     // store to data memory
    output logic memtoreg,     // write memory data (not ALU result) to register
    output logic mul_sel,      // select multiplier output
    output logic swin          // select switch input
);

    logic takeBranch;
    always_comb begin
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

            `LW: begin          // Rd = RAM[Rs + imm]
                w = 1'b1;
                imm = 1'b1;
                memread = 1'b1;
                memtoreg = 1'b1;
                ALUfunc = `RADD; // use adder for address calc
            end

            `SW: begin          // RAM[Rs + imm] = Rd
                imm = 1'b1;
                memwrite = 1'b1;
                ALUfunc = `RADD;
            end

            `MUL: begin         // Rd = multiply result
                w = 1'b1;
                mul_sel = 1'b1;
            end

            `LI: begin          // Rd = immediate
                w = 1'b1;
                imm = 1'b1;
                ALUfunc = `RB;  // pass operand b through
            end

            `SRA: begin         // Rd = Rd >>> imm
                w = 1'b1;
                imm = 1'b1;
                // handled specially in ALU or datapath
            end

            `IN: begin          // Rd = switches
                w = 1'b1;
                swin = 1'b1;
            end

            // branches (unchanged)
            `BEQ: takeBranch = flags[1];
            `BNE: takeBranch = ~flags[1];
            `BGE: takeBranch = ~flags[2];
            `BLO: takeBranch = flags[0];
            default: $error("unimplemented opcode %h", opcode);
        endcase

        if (takeBranch) begin
            PCincr = 1'b0;
            PCrelbranch = 1'b1;
        end
    end
endmodule