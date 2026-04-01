// pc.sv - picoRISC v9 Program Counter
// Supports increment (+1) and absolute branch (load)
module pc #(parameter Psize = 5)
(
    input  logic clk, reset,
    input  logic PCincr,
    input  logic PCabsbranch,
    input  logic [Psize-1:0] Branchaddr,
    output logic [Psize-1:0] PCout
);

always_ff @(posedge clk or posedge reset)
    if (reset)
        PCout <= {Psize{1'b0}};
    else if (PCabsbranch)
        PCout <= Branchaddr; // abs branch
    else if (PCincr)
        PCout <= PCout + {{(Psize-1){1'b0}}, 1'b1};

endmodule