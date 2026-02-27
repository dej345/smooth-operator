module picoMIPS #(parameter n = 8)
(
  input logic clk,  
  input logic [9:0] SW,
  output logic [n-1:0] LED
);       

    cpu #(.n(n)) myDesign (
        .clk(clk), 
        .reset(~SW[9]),         
        .sw(SW[7:0]),           // SW[7:0] = index i
        .sw8(SW[8]),            // SW[8] = handshake
        .outport(LED)
    );

endmodule