// cpu.sv - picoRISC
// 9-bit instructions
// Psize = 3 (8 entries)
//
// 1 register (accumulator)
// 2 ALUs, address calculation and accumulation
//
// MACW - multiple, accumulate, load word in a single instruction
// BRANCH handles polling and clearing


module cpu #(parameter n = 8)
(
    input  logic            clk,
    input  logic            reset,
    input  logic [n-1:0]    index,
    input  logic            handshake,
    output logic [n-1:0]    outport
);

    parameter Psize = 3;
    parameter Isize = 9;

    // instruction fields
    logic [Isize-1:0] instr;
    wire              opcode = instr[8];
    wire [2:0]        offset_raw = instr[7:5];
    wire [4:0]        kernel_raw = instr[4:0];

    // sign extend offset (signed), zero extend kernel (unsigned)
    wire [n-1:0] offset = {{(n-3){offset_raw[2]}}, offset_raw};
    wire [n-1:0] kernel = {{(n-5){1'b0}}, kernel_raw};

    // pc signals
    logic [2:0] pc_out;
    wire [2:0]  branch_target = instr[2:0];

    // decoder signals
    wire  poll = instr[3];
    logic PCabsbranch;
    logic clear;

    // data paths
    logic [n-1:0]       acc_data;
    logic [n-1:0]       rom_addr;
    logic [n-1:0]       rom_data;
    logic signed [15:0] mul_out;
    logic [n-1:0]       acc_plus_mul;

    // ---- Modules ----

    pc #(.Psize(Psize)) progCounter (
        .clk(clk), 
        .reset(reset),
        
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
        .poll(poll),
        .handshake(handshake),

        .PCabsbranch(PCabsbranch),
        .clear(clear)
        );

    alu #(.n(n)) alu1 (
        .a(index),
        .b(offset),

        .result(rom_addr)
        );

    rom #(.n(n)) wROM (
        .address(rom_addr),

        .data(rom_data)
        );

    signed_mult mult (
        .a(rom_data),
        .b(kernel),

        .out(mul_out)
        );

    alu #(.n(n)) alu2 (
        .a(acc_data),
        .b(mul_out[14:7]),

        .result(acc_plus_mul)
    );

    regs #(.n(n)) acc_reg (
        .clk(clk),

        .w(opcode),
        .clear(clear),
        .Wdata(acc_plus_mul),

        .Rdata(acc_data)
    );

    assign outport = acc_data;

endmodule