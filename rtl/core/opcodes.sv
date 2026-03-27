// opcodes.sv - picoRISC v7 instruction set
// 13-bit format: [12:10] opcode | [9:8] Rd | [7:6] Rs | [5:0] imm (signed)
//
// GP registers (2-bit addr): 00=R2, 01=R3, 10=R4
// Hardwired sources: BEQZ/BNEZ test SW8, LW uses SW[7:0], ADDI adds 0+imm

`define OP_ADD    3'b000  // Rd = Rs + Rd
`define OP_ADDI   3'b001  // Rd = 0 + sign_ext(imm)
`define OP_LW     3'b010  // Rd = WaveROM[SW + sign_ext(imm)]
`define OP_MUL    3'b011  // Rd = (Rs * Rd)[14:7]
`define OP_BEQZ   3'b100  // if SW8 == 0, PC += imm[Psize-1:0]
`define OP_BNEZ   3'b101  // if SW8 != 0, PC += imm[Psize-1:0]