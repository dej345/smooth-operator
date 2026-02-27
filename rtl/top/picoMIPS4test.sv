// synthesise to run on Altera DE1 for testing and demo
module picoMIPS4test(
  input logic fastclk,       // 50MHz Altera DE1 clock
  input logic [9:0] SW,      // Switches SW0..SW9
  output logic [7:0] LED,    // LEDs (active high)
  output logic [6:0] HEX0,   // 7-seg digit 0 (rightmost)  — low nibble of i
  output logic [6:0] HEX1,   // 7-seg digit 1              — high nibble of i
  output logic [6:0] HEX2,   // 7-seg digit 2 (unused, blank)
  output logic [6:0] HEX3    // 7-seg digit 3 (unused, blank)
);
  
  
  logic clk; // slow clock, about 10Hz
  
  counter c (.fastclk(fastclk),.clk(clk)); // slow clk from counter
  
  // to obtain the cost figure, synthesise your design without the counter 
  // and the picoMIPS4test module using Cyclone IV E as target
  // and make a note of the synthesis statistics
  cpu myDesign (
      .clk(clk),
      .reset(SW[8]),              // SW8 = reset
      .sw(SW[7:0]),         // SW[7:0] = index i
      .outport(LED)
  );

  // display logic
  hex7seg digit0 (.hex(SW[3:0]),  .seg(HEX0));  // ones (low nibble)
  hex7seg digit1 (.hex(SW[7:4]),  .seg(HEX1));  // tens (high nibble)
  
  // blank unused displays (all segments off = 7'b1111111 for active low)
  assign HEX2 = 7'b1111111;
  assign HEX3 = 7'b1111111;

  
endmodule  