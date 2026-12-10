`timescale 1ns / 1ps

module OSC_DIV (
    input wire rstn,
    input wire stdby,
    input wire [6:0] div,
    output reg clko = 1'b0
);
    always #5 clko = ~clko;
endmodule

module EF2_LOGIC_BUFG (
    input wire i,
    output wire o
);
    assign o = i;
endmodule

module tb_design_top_wrapper;
    wire [72:0] io;
    wire [3:0] led;
    reg [15:0] expected;
    integer step;

    design_top_wrapper dut (.io(io), .led(led));

    function automatic [15:0] model_next(input [15:0] value);
        begin
            model_next = {value[0] ^ value[4] ^ value[13] ^ value[15], value[15:1]};
        end
    endfunction

    initial begin
        repeat (4) @(posedge dut.sys_clk);
        #1;
        if (io[15:0] !== 16'hACE1 || io[31:16] !== 16'hACE1 ||
            io[49:34] !== 16'h0000 || io[33:32] !== 2'b11)
            $fatal(1, "Boot or seed loading failed: io=%h", io);

        expected = 16'hACE1;
        for (step = 1; step <= 256; step = step + 1) begin
            expected = model_next(expected);
            @(posedge dut.sys_clk);
            #1;
            if (io[15:0] !== expected || io[31:16] !== expected)
                $fatal(1, "State mismatch at step %0d: expected=%h io=%h",
                       step, expected, io);
            if (io[49:34] !== step[15:0] || io[33:32] !== 2'b11 ||
                io[72:50] !== 23'b0)
                $fatal(1, "Counter or GPIO status mismatch at step %0d", step);
            if (led !== {io[32], io[15], io[7], io[33]})
                $fatal(1, "LED mapping mismatch at step %0d", step);
        end

        force dut.u_dmrsg.reference_out = 16'h0000;
        #1;
        if (io[32] !== 1'b0 || led[3] !== 1'b0)
            $fatal(1, "Mismatch indication failed: state=%h reference=%h match=%b led=%b",
                   io[15:0], io[31:16], io[32], led[3]);
        release dut.u_dmrsg.reference_out;
        #1;
        if (io[32] !== 1'b1 || led[3] !== 1'b1)
            $fatal(1, "Match indication did not recover");

        $display("PASS: top-level startup, 256 states, GPIO, LEDs and mismatch indication");
        $finish;
    end
endmodule
