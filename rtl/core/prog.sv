// prog.sv - picoRISC Program Memory (ROM)
// 32 x 16-bit instructions
module prog #(parameter Psize = 5, Isize = 16)
(
    input  logic [Psize-1:0] address,
    output logic [Isize-1:0] I
);

    // FIXED: was [Isize:0] (17 bits), now [Isize-1:0] (16 bits)
    logic [Isize-1:0] progMem [(1<<Psize)-1:0];

    initial begin
    `ifdef MODEL_SIM
        $readmemh("prog.hex", progMem);
    `else
        $readmemh("../../prog/prog.hex", progMem);
    `endif
    end

    always_comb
        I = progMem[address];

endmodule