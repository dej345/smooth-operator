// synthesise to run on Altera DE1 for testing and demo
module picoMIPS4test(
  input logic fastclk,       // 50MHz Altera DE1 clock
  input logic [9:0] SW,      // Switches SW0..SW9
  output logic [7:0] LED,    // LEDs (active high)
  output logic [6:0] HEX0,
  output logic [6:0] HEX1,
  output logic [6:0] HEX4,  
  output logic [6:0] HEX5  
);
  
  
  logic clk; // slow clock, about 10Hz
  
  counter c (.fastclk(fastclk),.clk(clk)); // slow clk from counter
  
  // to obtain the cost figure, synthesise your design without the counter 
  // and the picoMIPS4test module using Cyclone IV E as target
  // and make a note of the synthesis statistics
  picoMIPS myDesign (
      .clk(clk),
      .SW(SW),
      .LED(LED)
  );

  // display logic
  /* input switches */
  hex7seg digit0 (.hex(SW[3:0]),  .seg(HEX0));  // ones (low nibble)
  hex7seg digit1 (.hex(SW[7:4]),  .seg(HEX1));  // tens (high nibble)

  /* output signal */
  hex7seg digit4 (.hex(LED[3:0]),  .seg(HEX4));  // ones (low nibble)
  hex7seg digit5 (.hex(LED[7:4]),  .seg(HEX5));  // tens (high nibble)

  
endmodule  