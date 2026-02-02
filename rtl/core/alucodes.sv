//-----------------------------------------------------
// File Name   : alucodes.sv
// Function    : pMIPS ALU function code definitions 
// Author:   tjk
// Last rev. 23 Oct 12 
//-----------------------------------------------------
//

/*

                        24-bit instruction width
            | opcode (6) | Rd (5) | Rs (5) | immediate/offset (8) |
                [23:18]    [17:13]   [12:8]         [7:0]

*/

`define RA   3'b000
`define RB   3'b001
`define RADD  3'b010
`define RSUB  3'b011  
`define RAND  3'b100
`define ROR   3'b101 
`define RXOR  3'b110  
`define RNOR  3'b111
