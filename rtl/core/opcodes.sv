// opcodes.sv - picoRISC v14 instruction set
// 10-bit format: [9:8] opcode (2) | [7:5] offset (3-bit signed) | [4:0] kernel (5-bit unsigned)
// Branches use [2:0] as absolute target (Psize=3)
// BEQZ also clears the accumulator (eliminates need for CLR opcode)

`define OP_MACW   2'b01  // acc += (ROM[SW + sign_ext(offset)] * kernel)[14:7]
`define OP_BEQZ   2'b10  // if SW8 == 0, PC = imm; always clears acc
`define OP_BNEZ   2'b11  // if SW8 != 0, PC = imm; preserves acc (result visible on LEDs)