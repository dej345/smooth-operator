/*
pc.sv - picoRISC
Uses only absolute branching and incrementing.
Program size is small enough that encoding with absolute branching results
in less overhead than using a signed value for relative branching e.g. -7 means 4 bit signed encoding.
*/
module pc #(parameter Psize = 4)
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