`timescale 1ns / 1ps

module gf2_matvec (
    input  wire [15:0] state_in,
    output wire [15:0] state_out
);
    wire feedback;

    assign feedback = state_in[0] ^ state_in[4]
                    ^ state_in[13] ^ state_in[15];
    assign state_out = {feedback, state_in[15:1]};
endmodule
