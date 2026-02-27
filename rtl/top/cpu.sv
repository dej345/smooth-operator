//------------------------------------
// File Name   : cpu.sv
// Function    : picoMIPS CPU top level encapsulating module, version 2
// Author      : tjk
// Ver 2 :  PC , prog memory, regs, ALU and decoder, no RAM
// Last revised: 27 Oct 2012
//------------------------------------

`include "../core/alucodes.sv"
module cpu #( parameter n = 8) // data bus width
(input logic clk,  
  input reset, // master reset
   input logic [n-1:0] sw,
  output logic[n-1:0] outport // need an output port, tentatively this will be the ALU output
);       
// declarations of local signals that connect CPU modules
// ALU
logic [2:0] ALUfunc; // ALU function
logic [3:0] flags; // ALU flags, routed to decoder
logic imm; // immediate operand signal
logic [n-1:0] Alub; // output from imm MUX


// registers
logic [n-1:0] Rdata1, Rdata2, Wdata; // Register data
logic w; // register write control


// Program Counter 
parameter Psize = 6; // up to 64 instructions
logic PCincr,PCabsbranch,PCrelbranch; // program counter control
logic [Psize-1 : 0]ProgAddress;


// Program Memory
parameter Isize = n+16; // Isize - instruction width
logic [Isize:0] I; // I - instruction code

logic memread, memwrite, memtoreg, mul_sel, swin;
logic [n-1:0] ALUresult;
logic [n-1:0] mem_readdata;
logic signed [15:0] mul_out;


// module instantiations
pc  #(.Psize(Psize)) progCounter (.clk(clk),.reset(reset),
        .PCincr(PCincr),
        .PCabsbranch(PCabsbranch),
        .PCrelbranch(PCrelbranch),
        .Branchaddr(I[Psize-1:0]), 
        .PCout(ProgAddress) );

prog #(.Psize(Psize),.Isize(Isize)) 
      progMemory (.address(ProgAddress),.I(I));

decoder  D (.opcode(I[Isize-1:Isize-6]),
            .PCincr(PCincr),
            .PCabsbranch(PCabsbranch), 
            .PCrelbranch(PCrelbranch),
            .flags(flags), // ALU flags
		  .ALUfunc(ALUfunc),.imm(imm),.w(w));

regs   #(.n(n))  gpr(.clk(clk),.w(w),
        .Wdata(Wdata),
		.Raddr2(I[Isize-7:Isize-11]),  // reg %d number
		.Raddr1(I[Isize-12:Isize-16]), // reg %s number
        .Rdata1(Rdata1),.Rdata2(Rdata2));

alu    #(.n(n))  iu(.a(Rdata1),.b(Alub),
       .func(ALUfunc),.flags(flags),
       .result(Wdata)); // ALU result -> destination reg

datamem #(.n(n)) dmem (
        .clk(clk),
        .memwrite(memwrite),
        .address(ALUresult),       // address = Rs + imm (from ALU)
        .writedata(Rdata2),        // store Rd value
        .readdata(mem_readdata)
    );

    
signed_mult mult (
        .a(Rdata1),                // Rs
        .b(Rdata2),                // Rd (or however you want to route it)
        .out(mul_out)
    );

// create MUX for immediate operand
assign Alub = (imm ? I[n-1:0] : Rdata2);

always_comb begin
        if (swin)
            Wdata = sw;                  // IN: read switches
        else if (memtoreg)
            Wdata = mem_readdata;              // LW: read from RAM
        else if (mul_sel)
            Wdata = mul_out[14:7];             // MUL: take bits [14:7] = >>7
        else
            Wdata = ALUresult;                 // default: ALU result
    end

    assign outport = Wdata;

endmodule
