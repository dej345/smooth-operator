module picoMIPS #(parameter n = 8)
(
  input logic clk,  
  input logic SW,
  output logic [n-1:0] LED
);       

    // use cpu for env test
    cpu #(.n(n)) myDesign (
        .clk(clk), 
        .reset(SW), 
        .outport(LED)
    );

endmodule