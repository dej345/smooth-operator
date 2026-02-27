// opcodes.sv
//-----------------------------------------------------
// File Name   : opcodes.sv
// Function    : picoMIPS opcode definitions 
// Note that Opcodes are 6 bits long and
// the opcodes of ALU instructions have the
// required 3-bit ALU code in the lowest 3 bits
//-----------------------------------------------------

/*
                        24-bit instruction width
            | opcode (6) | Rd (5) | Rs (5) | immediate/offset (8) |
                [23:18]    [17:13]   [12:8]         [7:0]
*/

`define NOP   6'b000000 // NOP
`define ADD   6'b000010 // ADD %d, %s;  %d = Rs + Rd, written to Rd
`define SUB   6'b000011 // SUB %d, %s;  %d = Rs - Rd
`define ADDI  6'b001010 // ADDI %d, %s, imm;  %d = Rs + imm
`define SUBI  6'b001011 // SUBI %d, %s, imm;  %d = Rs - imm
`define BNE   6'b011011 // BNE %d, %s, off;  if Rs-Rd != 0, PC += offset
`define BEQ   6'b011010 // BEQ %d, %s, off;  if Rs+Rd == 0, PC += offset
`define BGE   6'b011100
`define BLO   6'b011101
`define LW    6'b100010 // LW %d, %s, imm;  Rd = RAM[Rs + imm]
`define SW    6'b100011 // SW %d, %s, imm;  RAM[Rs + imm] = Rd
`define MUL   6'b100100 // MUL %d, %s;  Rd = (Rs * Rd)[14:7]
`define LI    6'b100101 // LI %d, imm;  Rd = imm