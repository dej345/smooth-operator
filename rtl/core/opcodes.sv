// opcodes.sv - picoRISC v9 instruction set
// 10-bit format: [9:7] opcode | [6] Rd | [5] Rs | [4:0] imm
// Registers (1-bit addr): 0=RA (temp), 1=RB (accumulator/LED)
// imm is 5-bit: signed for LW, unsigned for ADDI/MULI/branches

`define OP_ADD    3'b000  // Rd = Rs + Rd
`define OP_ADDI   3'b001  // Rd = 0 + imm
`define OP_LW     3'b010  // Rd = WaveROM[SW + sign_ext(imm)]
`define OP_MULI   3'b011  // Rd = (Rd * zero_ext(imm))[14:7]
`define OP_BEQZ   3'b100  // if SW8 == 0, PC = imm (absolute)
`define OP_BNEZ   3'b101  // if SW8 != 0, PC = imm (absolute)