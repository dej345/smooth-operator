// cpu.sv - picoRISC v13
// 10-bit instructions, 1 register (accumulator), MACW with real kernel values
// Format: [9:8] opcode | [7:5] offset (3-bit signed) | [4:0] kernel (5-bit unsigned)
// Branches: [3:0] absolute target
// Single shared ALU used for ROM address calc (SW + offset) during MACW,
// and for accumulation (acc + mul_result) during CLR/writeback.
// Since MACW does ROM_addr -> multiply -> accumulate in one cycle,
// the ALU computes the ROM address combinationally, then the accumulate
// is done separately on the write-back path.

module cpu #(parameter n = 8)
(
    input  logic clk,
    input  logic reset,
    input  logic [n-1:0] sw,
    input  logic sw8,
    output logic [n-1:0] outport
);

    parameter Psize = 4;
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

    // Branch target from lower 4 bits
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

    // ALU used for ROM address calculation: SW + sign_ext(offset)
    alu #(.n(n)) alu1 (
        .a(sw),
        .b(mac_offset),
        .result(rom_addr)
    );

    // ALU2 used for accumulate
    alu #(.n(n)) iu (
        .a(acc_data),
        .b(mul_out[14:7]),
        .result(acc_plus_mul)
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

    // Write-back: CLR writes 0, MACW writes acc + mul result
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