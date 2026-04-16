// decoder.sv - picoRISC
// 1-bit opcode, poll bit controls branch sense and accumulator clear
`include "opcodes.sv"

module decoder (
    input  logic       opcode,
    input  logic       poll,
    input  logic       handshake,

    output logic       PCabsbranch,
    output logic       clear
);

    always_comb begin
        PCabsbranch = 1'b0;
        clear       = 1'b0;

        case (opcode)
            `OP_MACW: begin
                // no branch, no clear
            end

            `OP_BRANCH: begin
                clear = ~poll; // when poll low  acc clears
                if (poll == handshake)
                    PCabsbranch = 1'b1;
            end
        endcase
    end

endmodule