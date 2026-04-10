/*
cpu.sv - picoRISC
10-bit instructions
Psize = 3 (8 entries)

1 register (accumulator)
2 ALUs, address calculation and accumulation

MACW - multiple, accumulate, load word in a single instruction
BEQZ clears accumulator while polling
*/

module cpu #(parameter n = 8)
(
    input  logic clk,
    input  logic reset,
    input  logic [n-1:0] index,
    input  logic handshake,
    output logic [n-1:0] outport // LEDs
);

    parameter Psize = 3;
    parameter Isize = 10;

    // Instruction fields
    logic [Isize-1:0] instr;
    logic [1:0]  opcode;        // 3 instructions -> 2 bits encoding
    logic [2:0]  offset_raw;    // -2 to 2 means either 3 bit signed or 3 bit unsigned + extra hw overhead
    logic [4:0]  kernel_raw;    // maximum kernal value of 22 -> requires 5 bit representation

    assign opcode         = instr[9:8];
    assign offset_raw = instr[7:5];
    assign kernel_raw = instr[4:0];

    // multiply accumulate values
    logic [n-1:0] offset;
    logic [n-1:0] kernel;
    assign offset = {{(n-3){offset_raw[2]}}, offset_raw};       // Sign extend 3 bits -> 8 bits
    assign kernel = {{(n-5){1'b0}}, kernel_raw};                // Zero extend 5 bit -> 8 bits
 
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
        .handshake(handshake),
        .PCincr(PCincr),
        .PCabsbranch(PCabsbranch),
        .is_clr(is_clr),
        .is_macw(is_macw)
    );
    
    // index +/- offset
    alu #(.n(n)) alu1 (
        .a(index),
        .b(offset),
        .result(rom_addr)
    );

    // Wave sample
    rom #(.n(n)) wROM (
        .address(rom_addr),
        .data(rom_data)
    );

    // sample * kernel
    signed_mult mult (
        .a(rom_data),
        .b(kernel),
        .out(mul_out)
    );

    // acc + mul_out[14:7]
    alu #(.n(n)) alu2 (
        .a(acc_data),
        .b(mul_out[14:7]),
        .result(acc_plus_mul)
    );

    //  BEQZ clears, MACW accumulates
    assign wdata = is_clr ? {n{1'b0}} : acc_plus_mul;
    assign acc_write = is_clr | is_macw;

    // Accumulator register
    regs #(.n(n)) acc (
        .clk(clk),
        .w(acc_write),
        .Wdata(wdata),
        .Rdata(acc_data)
    );

    assign outport = acc_data;

endmodule