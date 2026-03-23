// opcodes.sv - picoRISC instruction set
// 16-bit format: [15:12] opcode | [11:9] Rd | [8:6] Rs | [5:0] imm (signed)
// Registers: R0=0, R1=SW[7:0], R2=SW8, R3-R6=GP, R7=LED output

`define OP_NOP    4'b0000  // No operation
`define OP_ADD    4'b0001  // Rd = Rs + Rd
`define OP_ADDI   4'b0010  // Rd = Rs + sign_ext(imm)
`define OP_SUB    4'b0011  // Rd = Rs - Rd
`define OP_SUBI   4'b0100  // Rd = Rs - sign_ext(imm)
`define OP_LI     4'b0101  // Rd = sign_ext(imm)
`define OP_LW     4'b0110  // Rd = WaveROM[Rs + sign_ext(imm)]
`define OP_MUL    4'b0111  // Rd = (Rs * Rd)[14:7]
`define OP_BEQ    4'b1000  // if Rs == Rd, PC += sign_ext(imm)
`define OP_BNE    4'b1001  // if Rs != Rd, PC += sign_ext(imm)
`define OP_MOV    4'b1010  // Rd = Rs
`define OP_J      4'b1011  // PC = imm[4:0]
