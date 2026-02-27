// datamem.sv
module datamem #(parameter n = 8, Dsize = 8) // 256 x 8-bit
(
    input  logic clk,
    input  logic memwrite,                    // write enable
    input  logic [Dsize-1:0] address,         // 8-bit address
    input  logic [n-1:0] writedata,           // data to write
    output logic [n-1:0] readdata             // data read out
);

    logic [n-1:0] RAM [(1<<Dsize)-1:0];

    initial
        $readmemh("../../prog/wave.hex", RAM); // W[] preloaded here

    // write on clock edge
    always_ff @(posedge clk)
        if (memwrite)
            RAM[address] <= writedata;

    // combinational read
    always_comb
        readdata = RAM[address];

endmodule