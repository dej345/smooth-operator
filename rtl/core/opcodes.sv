// opcodes.sv - picoRISC
//
// 9-bit format: 
// MACW:         [8] opcode | [7:5] offset | [4:0] kernel
// BRANCH:       [8]=0      | [3] poll     | [2:0] target
//
// poll=0: branch when handshake LOW, clear acc
// poll=1: branch when handshake HIGH, keep acc

`define OP_BRANCH 1'b0
`define OP_MACW   1'b1