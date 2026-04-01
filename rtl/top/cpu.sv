// cpu.sv - picoRISC v9
// 10-bit instructions, 1-bit register addressing, MULI (multiply by immediate)
// Format: [9:7] opcode | [6] Rd | [5] Rs | [4:0] imm
// Registers: RA(0)=temp, RB(1)=accumulator/LED
// SW[7:0] and SW8 hardwired into datapath

module cpu #(parameter n = 8)
(
    input  logic clk,
    input  logic reset,
    input  logic [n-1:0] sw,
    input  logic sw8,
    output logic [n-1:0] outport
);

    parameter Psize = 5;
    parameter Isize = 10;

    // Instruction fields
    logic [Isize-1:0] instr;
    logic [2:0]  opcode;
    logic        rd_addr, rs_addr;
    logic [4:0]  imm;
    logic [n-1:0] imm_sext;   // sign-extended (for LW)
    logic [n-1:0] imm_zext;   // zero-extended (for ADDI, MULI)

    assign opcode  = instr[9:7];
    assign rd_addr = instr[6];
    assign rs_addr = instr[5];
    assign imm     = instr[4:0];
    assign imm_sext = {{(n-5){imm[4]}}, imm};  // sign-extend for LW
    assign imm_zext = {{(n-5){1'b0}}, imm};     // zero-extend for ADDI/MULI

    // Control signals
    logic PCincr, PCabsbranch;
    logic imm_sel, reg_write, mul_sel, rom_load;

    // Data paths
    logic [Psize-1:0] pc_out;
    logic [n-1:0] rs_data, rd_data;
    logic [n-1:0] alu_a, alu_b;
    logic [n-1:0] alu_result;
    logic [n-1:0] rom_data;
    logic signed [15:0] mul_out;
    logic [n-1:0] wdata;

    wire [Psize-1:0] branch_target = imm[Psize-1:0];

    // ---- Modules ----

    pc #(.Psize(Psize)) progCounter (
        .clk(clk), .reset(reset),
        .PCincr(PCincr),
        .PCabsbranch(PCabsbranch),
        .Branchaddr(branch_target),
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
        .PCabsbranch(PCabsbranch),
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

    // Signed multiplier: for MULI, one operand is Rd, the other is the immediate
    signed_mult mult (
        .a(rd_data),
        .b(imm_zext),
        .out(mul_out)
    );

    // ALU input A mux
    //   rom_load -> sw[7:0]  (LW: base address)
    //   imm_sel  -> 0        (ADDI: constant zero)
    //   default  -> rs_data  (ADD: register)
    always_comb begin
        if (rom_load)
            alu_a = sw;
        else if (imm_sel)
            alu_a = {n{1'b0}};
        else
            alu_a = rs_data;
    end

    // ALU input B: sign-extended immediate for LW, zero-extended for ADDI, or Rd register
    always_comb begin
        if (rom_load)
            alu_b = imm_sext;     // LW: signed offset
        else if (imm_sel)
            alu_b = imm_zext;     // ADDI: unsigned value
        else
            alu_b = rd_data;      // ADD: register
    end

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

    // Write-back MUX (3:1)
    always_comb begin
        if (rom_load)
            wdata = rom_data;
        else if (mul_sel)
            wdata = mul_out[14:7];
        else
            wdata = alu_result;
    end

endmodule