// cpu.sv - picoRISC v7
// 13-bit instructions, add-only ALU, 2-bit register addressing
// SW[7:0] and SW8 are hardwired into the datapath (not in register file)

module cpu #(parameter n = 8)
(
    input  logic clk,
    input  logic reset,
    input  logic [n-1:0] sw,
    input  logic sw8,
    output logic [n-1:0] outport
);

    parameter Psize = 5;
    parameter Isize = 13;

    // Instruction fields
    logic [Isize-1:0] instr;
    logic [2:0]  opcode;
    logic [1:0]  rd_addr, rs_addr;
    logic [5:0]  imm;
    logic [n-1:0] imm_ext;

    assign opcode  = instr[12:10];
    assign rd_addr = instr[9:8];
    assign rs_addr = instr[7:6];
    assign imm     = instr[5:0];
    assign imm_ext = {{(n-6){imm[5]}}, imm}; // sign-extend 6-bit to 8-bit

    // Control signals
    logic PCincr, PCrelbranch;
    logic imm_sel, reg_write, mul_sel, rom_load;

    // Data paths
    logic [Psize-1:0] pc_out;
    logic [n-1:0] rs_data, rd_data;
    logic [n-1:0] alu_a, alu_b;
    logic [n-1:0] alu_result;
    logic [n-1:0] rom_data;
    logic signed [15:0] mul_out;
    logic [n-1:0] wdata;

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
        .sw8(sw8),
        .PCincr(PCincr),
        .PCrelbranch(PCrelbranch),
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
        .outport(outport)
    );

    // ALU input A: for LW use SW[7:0], for ADDI use constant 0, otherwise Rs
    always_comb begin
        if (rom_load)
            alu_a = sw;          // LW: base address is SW[7:0]
        else if (imm_sel && !rom_load)
            alu_a = {n{1'b0}};   // ADDI: 0 + imm
        else
            alu_a = rs_data;     // ADD: Rs register
    end

    // ALU input B: immediate or Rd register
    assign alu_b = imm_sel ? imm_ext : rd_data;

    // ALU: add only
    alu #(.n(n)) iu (
        .a(alu_a),
        .b(alu_b),
        .result(alu_result)
    );

    // Wave ROM
    rom #(.n(n)) wROM (
        .address(alu_result),
        .data(rom_data)
    );

    // Signed multiplier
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