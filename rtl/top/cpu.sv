// cpu.sv - picoRISC v14
// 10-bit instructions, Psize=3 (8 entries), 1 register (accumulator)
// MACW: acc += (ROM[SW + offset] * kernel)[14:7]
// BEQZ clears accumulator while polling, BNEZ preserves it
// Two ALU instances: address calc and accumulate

module cpu #(parameter n = 8)
(
    input  logic clk,
    input  logic reset,
    input  logic [n-1:0] sw,
    input  logic sw8,
    output logic [n-1:0] outport
);

    parameter Psize = 3;
    parameter Isize = 10;

    // Instruction fields
    logic [Isize-1:0] instr;
    logic [1:0]  opcode;
    logic [2:0]  mac_offset_raw;
    logic [4:0]  mac_kernel_raw;

    assign opcode         = instr[9:8];
    assign mac_offset_raw = instr[7:5];
    assign mac_kernel_raw = instr[4:0];

    // Sign-extend 3-bit offset to 8 bits
    logic [n-1:0] mac_offset;
    assign mac_offset = {{(n-3){mac_offset_raw[2]}}, mac_offset_raw};

    // Zero-extend 5-bit kernel to 8 bits
    logic [n-1:0] mac_kernel;
    assign mac_kernel = {{(n-5){1'b0}}, mac_kernel_raw};

    // Branch target from lower 3 bits
    wire [Psize-1:0] branch_target = instr[Psize-1:0];

    // Control signals
    logic PCincr, PCabsbranch;
    logic is_clr, is_macw;

    // Data paths
    logic [Psize-1:0] pc_out;
    logic [n-1:0] acc_data;
    logic [n-1:0] rom_addr;
    logic [n-1:0] rom_data;
    logic signed [15:0] mul_out;
    logic [n-1:0] acc_plus_mul;
    logic [n-1:0] wdata;
    logic acc_write;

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
        .is_clr(is_clr),
        .is_macw(is_macw)
    );

    // ALU1: ROM address calculation SW + sign_ext(offset)
    alu #(.n(n)) alu1 (
        .a(sw),
        .b(mac_offset),
        .result(rom_addr)
    );

    // Waveform ROM
    rom #(.n(n)) wROM (
        .address(rom_addr),
        .data(rom_data)
    );

    // Signed multiplier: ROM sample * kernel value
    signed_mult mult (
        .a(rom_data),
        .b(mac_kernel),
        .out(mul_out)
    );

    // ALU2: accumulate acc + mul_out[14:7]
    alu #(.n(n)) alu2 (
        .a(acc_data),
        .b(mul_out[14:7]),
        .result(acc_plus_mul)
    );

    // Write-back: BEQZ clears, MACW accumulates
    assign wdata = is_clr ? {n{1'b0}} : acc_plus_mul;
    assign acc_write = is_clr | is_macw;

    // Accumulator register
    regs #(.n(n)) acc_reg (
        .clk(clk),
        .w(acc_write),
        .Wdata(wdata),
        .Rdata(acc_data),
        .outport(outport)
    );

endmodule