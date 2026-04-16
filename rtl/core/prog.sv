// prog.sv - picoRISC Program Memory (ROM)
// 8 x 9-bit instructions
module prog #(
    parameter Psize = 3, 
    parameter Isize = 9
)(
    input  logic [Psize-1:0] address,
    
    output logic [Isize-1:0] I
);

    logic [Isize-1:0] progMem [0:(1<<Psize)-1];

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