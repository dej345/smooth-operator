//------------------------------------
// File Name   : cpu.sv
// Function    : picoMIPS CPU top level encapsulating module
//------------------------------------

`include "../core/alucodes.sv"
module cpu #( parameter n = 8) // data bus width
(input logic clk,  
  input reset,                   // master reset (active high internally)
  input logic [n-1:0] sw,       // SW[7:0] = index i
  input logic sw8,               // SW[8] = handshake
  output logic[n-1:0] outport   // output port (to LEDs)
);       

// ALU
logic [2:0] ALUfunc;
logic [3:0] flags;
logic imm;
logic [n-1:0] Alub;

// registers
logic [n-1:0] Rdata1, Rdata2, Wdata;
logic w;

// Program Counter 
parameter Psize = 6; // up to 64 instructions
logic PCincr, PCabsbranch, PCrelbranch;
logic [Psize-1 : 0] ProgAddress;

// Program Memory
parameter Isize = n+16; // instruction width = 24
logic [Isize:0] I;

// Data Memory
logic memwrite, memtoreg;
logic [n-1:0] ALUresult;
logic [n-1:0] mem_readdata;

// Multiplier
logic mul_sel;
logic signed [15:0] mul_out;

// Switch input (unused IN instruction signal — kept for compatibility)
logic swin;

// Register output for LEDs
logic [n-1:0] outport_reg;


// module instantiations
pc  #(.Psize(Psize)) progCounter (
    .clk(clk), .reset(reset),
    .PCincr(PCincr),
    .PCabsbranch(PCabsbranch),
    .PCrelbranch(PCrelbranch),
    .Branchaddr(I[Psize-1:0]), 
    .PCout(ProgAddress)
);

prog #(.Psize(Psize), .Isize(Isize)) 
    progMemory (.address(ProgAddress), .I(I));

decoder D (
    .opcode(I[Isize-1:Isize-6]),
    .PCincr(PCincr),
    .PCabsbranch(PCabsbranch), 
    .PCrelbranch(PCrelbranch),
    .flags(flags),
    .ALUfunc(ALUfunc), .imm(imm), .w(w),
    .memread(), // not used
    .memwrite(memwrite),
    .memtoreg(memtoreg),
    .mul_sel(mul_sel),
    .swin(swin)
);

regs #(.n(n)) gpr (
    .clk(clk), .w(w),
    .Wdata(Wdata),
    .Raddr2(I[Isize-7:Isize-11]),   // Rd
    .Raddr1(I[Isize-12:Isize-16]),  // Rs
    .Rdata1(Rdata1), .Rdata2(Rdata2),
    // hardwired inputs
    .sw(sw),                         // SW[7:0] accessible via %1
    .sw8(sw8),                       // SW[8] accessible via %2
    // dedicated output
    .outport_reg(outport_reg)        // always outputs register %7
);

alu #(.n(n)) iu (
    .a(Rdata1), .b(Alub),
    .func(ALUfunc), .flags(flags),
    .result(ALUresult)
);

datamem #(.n(n)) dmem (
    .clk(clk),
    .memwrite(memwrite),
    .address(ALUresult),
    .writedata(Rdata2),
    .readdata(mem_readdata)
);

signed_mult mult (
    .a(Rdata1),                // Rs
    .b(Rdata2),                // Rd
    .out(mul_out)
);

// immediate operand MUX
assign Alub = (imm ? I[n-1:0] : Rdata2);

// write-back MUX: selects what gets written to register file
always_comb begin
    if (swin)
        Wdata = sw;                     // IN instruction (kept for compatibility)
    else if (memtoreg)
        Wdata = mem_readdata;           // LW: from data memory
    else if (mul_sel)
        Wdata = mul_out[14:7];          // MUL: bits [14:7] per spec
    else
        Wdata = ALUresult;              // default: ALU result
end

// LED output: always shows register %7 (stable during branches)
assign outport = outport_reg;

endmodule