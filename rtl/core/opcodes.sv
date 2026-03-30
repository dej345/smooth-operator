// opcodes.sv - picoRISC v8 instruction set
// 12-bit format: [11:9] opcode | [8:7] Rd | [6:5] Rs | [4:0] imm (5-bit)
// imm is signed (-16..+15) for ADDI/LW, unsigned (0..31) for BEQZ/BNEZ
//
// GP registers (2-bit addr): 00=R2, 01=R3, 10=R4
// Hardwired sources: BEQZ/BNEZ test SW8, LW uses SW[7:0], ADDI adds 0+imm

`define OP_ADD    3'b000  // Rd = Rs + Rd
`define OP_ADDI   3'b001  // Rd = 0 + sign_ext(imm)
`define OP_LW     3'b010  // Rd = WaveROM[SW + sign_ext(imm)]
`define OP_MUL    3'b011  // Rd = (Rs * Rd)[14:7]
`define OP_BEQZ   3'b100  // if SW8 == 0, PC = imm (absolute)
`define OP_BNEZ   3'b101  // if SW8 != 0, PC = imm (absolute)