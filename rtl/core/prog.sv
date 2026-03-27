// prog.sv - picoRISC Program Memory (ROM)
// 32 x 16-bit instructions
module prog #(
    parameter Psize = 5, 
    parameter Isize = 15
)(
    input  logic [Psize-1:0] address,
    output logic [Isize-1:0] I
);

    logic [Isize-1:0] progMem [(1<<Psize)-1:0];

    initial begin
    `ifdef MODEL_SIM
        $readmemh("prog.hex", progMem);
    `else
        $readmemh("../prog/prog.hex", progMem);
    `endif
    end

    always_comb
        I = progMem[address];

endmodule