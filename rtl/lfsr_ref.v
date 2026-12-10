`timescale 1ns / 1ps

module lfsr_ref (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        load_seed,
    input  wire [15:0] seed_in,
    output reg  [15:0] state_out
);
    wire feedback;

    assign feedback = state_out[0] ^ state_out[4]
                    ^ state_out[13] ^ state_out[15];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state_out <= 16'h0000;
        else if (load_seed)
            state_out <= seed_in;
        else
            state_out <= {feedback, state_out[15:1]};
    end
endmodule
