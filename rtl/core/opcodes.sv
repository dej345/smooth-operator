// opcodes.sv
//-----------------------------------------------------
// File Name   : opcodes.sv
// Function    : picoMIPS opcode definitions 
//               for example 28 Feb 14
// only 6 opcodes:   NOP, ADD, SUB, ADDI, SUBI, BNE
// Note that Opcodes are 6 bits long and
// the opcodes of ALU instructions have the
// required 3-bit ALU code in the lowest 3 bits
// Author:   tjk
// Last rev. 19 Apr 24
//-----------------------------------------------------

`define NOP   6'b000000 // NOP
`define ADD   6'b000010 // ADD %d, %s;  %d = %d+%s
`define SUB   6'b000011
`define ADDI  6'b001010 // ADDI %d, %s, imm ;  %d = %s + imm
`define SUBI  6'b001011 // SUBI %d, %s, imm ;  %d = %s + imm
`define BNE   6'b011011 //`define BNE %d, %s, imm; PC = (%d!=%s? PC+ imm : PC+1)
`define BEQ   6'b011010
`define BGE   6'b011100
`define BLO   6'b011101
`define LW    6'b100010 // Load word from data memory: LW %d, %s  (Rd = RAM[Rs + imm])
`define SW    6'b100011 // Store word to data memory: SW %d, %s  (RAM[Rs + imm] = Rd)
`define MUL   6'b100100 // Multiply: MUL %d, %s  (Rd = (Rs * Rd) >> 7)
`define LI    6'b100101 // Load immediate: LI %d, imm  (Rd = imm)
`define SRA   6'b100110 // Shift right arithmetic: SRA %d, imm  (Rd = Rd >>> imm)
`define IN    6'b100111 // Input from switches: IN %d  (Rd = switches)