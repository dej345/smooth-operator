// opcodes.sv - picoRISC v5 instruction set
// 16-bit format: [15:12] opcode | [11:9] Rd | [8:6] Rs | [5:0] imm (signed)
// Registers: R0=SW[7:0], R1=SW8, R2=sample, R3=kernel, R4=acc/LED

`define OP_ADD    4'b0001  // Rd = Rs + Rd
`define OP_LI     4'b0101  // Rd = sign_ext(imm)
`define OP_LW     4'b0110  // Rd = WaveROM[Rs + sign_ext(imm)]
`define OP_MUL    4'b0111  // Rd = (Rs * Rd)[14:7]
`define OP_BEQZ   4'b1000  // if Rs == 0, PC += sign_ext(imm)
`define OP_BNEZ   4'b1001  // if Rs != 0, PC += sign_ext(imm)
`define OP_MOV    4'b1010  // Rd = Rs