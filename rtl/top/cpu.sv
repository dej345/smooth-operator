// cpu.sv - picoRISC CPU top level
// 8-bit processor for Gaussian convolution
// 16-bit instructions, 8 registers, wave ROM, kernel ROM, signed multiplier

`include "alucodes.sv"

module cpu #(parameter n = 8)
(
    input  logic clk,
    input  logic reset,
    input  logic [n-1:0] sw,
    input  logic sw8,
    output logic [n-1:0] outport
);

    parameter Psize = 5;   // 5-bit PC = 32 slots
    parameter Isize = 16;  // 16-bit instructions

    // Instruction fields
    logic [Isize-1:0] instr;
    logic [3:0]  opcode;
    logic [2:0]  rd_addr, rs_addr;
    logic [5:0]  imm;
    logic [n-1:0] imm_ext; // sign extension

    assign opcode  = instr[15:12];
    assign rd_addr = instr[11:9];
    assign rs_addr = instr[8:6];
    assign imm    = instr[5:0];
    assign imm_ext = {{(n-6){imm[5]}}, imm};

    // Control signals
    logic PCincr, PCrelbranch, PCabsjump;
    logic [2:0] ALUfunc;
    logic imm_sel, reg_write, mul_sel, rom_load, kern_load;
    logic zero_flag;

    // Data paths
    logic [Psize-1:0] pc_out;
    logic [n-1:0] rs_data, rd_data;
    logic [n-1:0] alu_b;
    logic [n-1:0] alu_result;
    logic [n-1:0] rom_data;
    logic [n-1:0] kern_data;
    logic signed [15:0] mul_out;
    logic [n-1:0] wdata;

    // Branch address (use lower Psize bits of imm)
    wire [Psize-1:0] branch_offset = imm[Psize-1:0];

    // ---- Module Instantiations ----

    pc #(.Psize(Psize)) progCounter (
        .clk(clk), .reset(reset),
        .PCincr(PCincr),
        .PCrelbranch(PCrelbranch),
        .PCabsjump(PCabsjump),
        .BranchAddr(branch_offset),
        .PCout(pc_out)
    );

    prog #(.Psize(Psize), .Isize(Isize)) progMemory (
        .address(pc_out),
        .I(instr)
    );

    decoder dec (
        .opcode(opcode),
        .zero_flag(zero_flag),
        .PCincr(PCincr),
        .PCrelbranch(PCrelbranch),
        .PCabsjump(PCabsjump),
        .ALUfunc(ALUfunc),
        .imm(imm_sel),
        .w(reg_write),
        .mul_sel(mul_sel),
        .rom_load(rom_load),
        .kern_load(kern_load)
    );

    regs #(.n(n)) gpr (
        .clk(clk), .w(reg_write),
        .Wdata(wdata),
        .Raddr1(rs_addr),
        .Raddr2(rd_addr),
        .Rdata1(rs_data),
        .Rdata2(rd_data),
        .sw(sw), .sw8(sw8),
        .outport(outport)
    );

    // ALU B-input mux: immediate or Rd
    assign alu_b = imm_sel ? imm_ext : rd_data;

    alu #(.n(n)) iu (
        .a(rs_data),
        .b(alu_b),
        .func(ALUfunc),
        .result(alu_result),
        .zero_flag(zero_flag)
    );

    // Wave ROM: address = ALU result (Rs + imm for LW)
    waverom #(.n(n)) wROM (
        .address(alu_result),
        .data(rom_data)
    );

    // Signed multiplier: Rs * Rd
    signed_mult mult (
        .a(rs_data),
        .b(rd_data),
        .out(mul_out)
    );

    // Write-back MUX
    always_comb begin
        if (kern_load)
            wdata = kern_data;          // LK: from kernel ROM
        else if (rom_load)
            wdata = rom_data;           // LW: from wave ROM
        else if (mul_sel)
            wdata = mul_out[14:7];      // MUL: bits [14:7] per spec
        else
            wdata = alu_result;         // default: ALU result
    end

endmodule
