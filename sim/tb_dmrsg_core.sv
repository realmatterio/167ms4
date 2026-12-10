`timescale 1ns / 1ps

module tb_dmrsg_core;
    localparam [15:0] INITIAL_SEED = 16'hACE1;
    localparam integer PERIOD_STEPS = 65535;

    reg clk = 1'b0;
    reg rst_n = 1'b1;
    reg load_seed = 1'b0;
    reg [15:0] seed_in = INITIAL_SEED;
    wire [15:0] state_out;
    wire [15:0] reference_out;
    wire match_flag;
    wire rng_valid;
    reg [15:0] expected;
    integer step;

    always #5 clk = ~clk;

    dmrsg_core dut (
        .clk           (clk),
        .rst_n         (rst_n),
        .load_seed     (load_seed),
        .seed_in       (seed_in),
        .state_out     (state_out),
        .reference_out (reference_out),
        .match_flag    (match_flag),
        .rng_valid     (rng_valid)
    );

    function automatic [15:0] model_next(input [15:0] value);
        reg feedback_bit;
        begin
            feedback_bit = value[0] ^ value[4] ^ value[13] ^ value[15];
            model_next = {feedback_bit, value[15:1]};
        end
    endfunction

    initial begin
        #1 rst_n = 1'b0;
        repeat (2) @(negedge clk);
        rst_n = 1'b1;
        load_seed = 1'b1;

        repeat (2) begin
            @(posedge clk);
            #1;
            if (state_out !== INITIAL_SEED || reference_out !== INITIAL_SEED)
                $fatal(1, "Seed load/hold failed: matrix=%h reference=%h",
                       state_out, reference_out);
            if (!match_flag || !rng_valid)
                $fatal(1, "Seed state should be matching and valid");
        end

        load_seed = 1'b0;
        expected = INITIAL_SEED;
        for (step = 1; step <= PERIOD_STEPS; step = step + 1) begin
            expected = model_next(expected);
            @(posedge clk);
            #1;
            if (state_out !== expected || reference_out !== expected)
                $fatal(1, "Mismatch at step %0d: expected=%h matrix=%h reference=%h",
                       step, expected, state_out, reference_out);
            if (!match_flag || !rng_valid)
                $fatal(1, "Status mismatch at step %0d: match=%b valid=%b",
                       step, match_flag, rng_valid);
            if ((expected == INITIAL_SEED) && (step != PERIOD_STEPS))
                $fatal(1, "Seed repeated early at step %0d", step);
        end

        if (expected !== INITIAL_SEED)
            $fatal(1, "Expected period %0d did not return to seed", PERIOD_STEPS);

        $display("PASS: %0d steps, no divergence, no zero state, returned to seed",
                 PERIOD_STEPS);
        $finish;
    end
endmodule
