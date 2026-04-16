// pc.sv - picoRISC Program Counter
// increment by default, loads branch target when PCabsbranch high
module pc #(parameter Psize = 3)
(
    input  logic             clk, 
    input  logic             reset,
    input  logic             PCabsbranch,
    input  logic [Psize-1:0] Branchaddr,
    output logic [Psize-1:0] PCout
);

    always_ff @(posedge clk or posedge reset)
        if (reset)
            PCout <= '0;
        else if (PCabsbranch)
            PCout <= Branchaddr;
        else
            PCout <= PCout + 1'b1;

endmodule