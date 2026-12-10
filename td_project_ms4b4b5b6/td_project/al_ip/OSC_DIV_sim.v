// Verilog netlist created by TD v4.6.64949
// Wed Apr 12 14:05:31 2023

`timescale 1ns / 1ps
module OSC_DIV  // al_ip/OSC_DIV.v(14)
  (
  div,
  rstn,
  stdby,
  clko
  );

  input [6:0] div;  // al_ip/OSC_DIV.v(18)
  input rstn;  // al_ip/OSC_DIV.v(16)
  input stdby;  // al_ip/OSC_DIV.v(17)
  output clko;  // al_ip/OSC_DIV.v(15)


  EF2_PHY_CONFIG #(
    .DONE_PERSISTN("ENABLE"),
    .INIT_PERSISTN("ENABLE"),
    .JTAG_PERSISTN("DISABLE"),
    .PROGRAMN_PERSISTN("DISABLE"))
    config_inst ();
  EF2_PHY_OSCDIV #(
    .half_cycle(1.900000))
    inst (
    .div({open_n47,div}),
    .rstn(rstn),
    .stdby(stdby),
    .clko(clko));  // al_ip/OSC_DIV.v(20)

endmodule 

