// cpu.sv - picoRISC
`include "../core/alucodes.sv"

module cpu #(parameter n = 8)
(
    input  logic clk,
    input  logic reset,
    input  logic [n-1:0] sw,
    input  logic sw8,
    output logic [n-1:0] outport
);

    parameter Psize = 5;
    parameter Isize = 16;

    // Instruction fields
    logic [Isize-1:0] instr;
    logic [3:0]  opcode;
    logic [2:0]  rd_addr, rs_addr;
    logic [5:0]  imm;
    logic [n-1:0] imm_ext;

    assign opcode  = instr[15:12];
    assign rd_addr = instr[11:9];
    assign rs_addr = instr[8:6];
    assign imm     = instr[5:0];
    assign imm_ext = {{(n-6){imm[5]}}, imm};

    // Control signals
    logic PCincr, PCrelbranch;
    logic [1:0] ALUfunc;
    logic imm_sel, reg_write, mul_sel, rom_load;

    // Data paths
    logic [Psize-1:0] pc_out;
    logic [n-1:0] rs_data, rd_data;
    logic [n-1:0] alu_b;
    logic [n-1:0] alu_result;
    logic [n-1:0] rom_data;
    logic signed [15:0] mul_out;
    logic [n-1:0] wdata;

    // Zero detect on Rs for BEQZ/BNEZ
    logic rs_is_zero;
    assign rs_is_zero = (rs_data == {n{1'b0}});

    wire [Psize-1:0] branch_offset = imm[Psize-1:0];

    // ---- Modules ----

    pc #(.Psize(Psize)) progCounter (
        .clk(clk), .reset(reset),
        .PCincr(PCincr),
        .PCrelbranch(PCrelbranch),
        .Branchaddr(branch_offset),
        .PCout(pc_out)
    );

    prog #(.Psize(Psize), .Isize(Isize)) progMemory (
        .address(pc_out),
        .I(instr)
    );

    decoder dec (
        .opcode(opcode),
        .rs_is_zero(rs_is_zero),
        .PCincr(PCincr),
        .PCrelbranch(PCrelbranch),
        .ALUfunc(ALUfunc),
        .imm(imm_sel),
        .w(reg_write),
        .mul_sel(mul_sel),
        .rom_load(rom_load)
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

    assign alu_b = imm_sel ? imm_ext : rd_data;

    alu #(.n(n)) iu (
        .a(rs_data),
        .b(alu_b),
        .func(ALUfunc),
        .result(alu_result)
    );

    // Wave ROM: module is called "rom", file is rom.sv
    rom #(.n(n)) wROM (
        .address(alu_result),
        .data(rom_data)
    );

    signed_mult mult (
        .a(rs_data),
        .b(rd_data),
        .out(mul_out)
    );

    // Write-back MUX
    always_comb begin
        if (rom_load)
            wdata = rom_data;
        else if (mul_sel)
            wdata = mul_out[14:7];
        else
            wdata = alu_result;
    end

endmodule