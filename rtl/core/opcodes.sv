// opcodes.sv - picoRISC v13 instruction set
// 10-bit format: [9:8] opcode (2) | [7:5] offset (3-bit signed) | [4:0] kernel (5-bit unsigned)
// Branches use [3:0] as absolute target
// Single accumulator register, MACW fused MAC with real kernel values in instruction

`define OP_CLR    2'b00  // acc = 0
`define OP_MACW   2'b01  // acc += (ROM[SW + sign_ext(offset)] * kernel)[14:7]
`define OP_BEQZ   2'b10  // if SW8 == 0, PC = imm[3:0]
`define OP_BNEZ   2'b11  // if SW8 != 0, PC = imm[3:0]