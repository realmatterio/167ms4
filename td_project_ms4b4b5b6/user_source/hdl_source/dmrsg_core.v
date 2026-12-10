`timescale 1ns / 1ps

module dmrsg_core (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        load_seed,
    input  wire [15:0] seed_in,
    output reg  [15:0] state_out,
    output wire [15:0] reference_out,
    output wire        match_flag,
    output wire        rng_valid
);
    wire [15:0] advanced_state;

    gf2_matvec matrix_step (
        .state_in  (state_out),
        .state_out (advanced_state)
    );

    lfsr_ref reference_step (
        .clk       (clk),
        .rst_n     (rst_n),
        .load_seed (load_seed),
        .seed_in   (seed_in),
        .state_out (reference_out)
    );

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state_out <= 16'h0000;
        else if (load_seed)
            state_out <= seed_in;
        else
            state_out <= advanced_state;
    end

    assign match_flag = rst_n && (state_out == reference_out);
    assign rng_valid = |state_out;
endmodule
