///////////////////////////////////////////////////////////////////////////////
// Copyright (c) 2011-2023 Anlogic, Inc.
// All Right Reserved.
///////////////////////////////////////////////////////////////////////////////
//
//
//   Vendor : Anlogic
//   Version : 1.0
//   Description : 
//   Filename : design_top_wrapper.v
//   Timestamp :
//
///////////////////////////////////////////////////////////////////////////////
//
// Revision:
//    2023/01/03 - 1.0 - Initial version.
//
///////////////////////////////////////////////////////////////////////////////

`timescale  1 ps / 1 ps

module design_top_wrapper(
output wire [72:0] io,
output wire [3:0] led
);

wire sys_clk;
wire clko;
OSC_DIV u_oscdiv( .rstn(1'b1), .stdby(1'b0), .div(7'b000_0100), .clko(clko) );

EF2_LOGIC_BUFG BUFG_inst(
.o(sys_clk),
.i(clko)
);

reg [2:0] boot_cnt = 3'b000;
reg [15:0] step_counter = 16'h0000;
wire load_seed = (boot_cnt < 3'd4);
wire [15:0] state_out;
wire [15:0] reference_out;
wire match_flag;
wire rng_valid;

always @(posedge sys_clk) begin
    if (boot_cnt < 3'd7)
        boot_cnt <= boot_cnt + 1'b1;
    if (load_seed)
        step_counter <= 16'h0000;
    else
        step_counter <= step_counter + 1'b1;
end

dmrsg_core u_dmrsg (
    .clk           (sys_clk),
    .rst_n         (1'b1),
    .load_seed     (load_seed),
    .seed_in       (16'hACE1),
    .state_out     (state_out),
    .reference_out (reference_out),
    .match_flag    (match_flag),
    .rng_valid     (rng_valid)
);

assign io[15:0]  = state_out;
assign io[31:16] = reference_out;
assign io[32]    = match_flag;
assign io[33]    = rng_valid;
assign io[49:34] = step_counter;
assign io[72:50] = 23'b0;

assign led[0] = rng_valid;
assign led[1] = state_out[7];
assign led[2] = state_out[15];
assign led[3] = match_flag;

endmodule

module breath_led
#(
parameter CNT_1US_MAX = 6'd49 ,
parameter CNT_1MS_MAX = 10'd999 ,
parameter CNT_1S_MAX = 10'd999
)
(
input wire sys_clk , //系统时钟50MHz
input wire sys_rst_n , //全局复位

 output reg led_out //输出信号，控制led灯
 );

 ////
 //\* Parameter and Internal Signal \//
 ////
 //reg define
 reg [5:0] cnt_1us ;
 reg [9:0] cnt_1ms ;
 reg [9:0] cnt_1s ;
 reg cnt_1s_en ;

 ///
 //\* Main Code \//
 ////
 //cnt_1us:1us计数器
 always@(posedge sys_clk or negedge sys_rst_n)
 if(sys_rst_n == 1'b0)
 cnt_1us <= 6'b0;
 else if(cnt_1us == CNT_1US_MAX)
 cnt_1us <= 6'b0;
 else
 cnt_1us <= cnt_1us + 1'b1;

 //cnt_1ms:1ms计数器
 always@(posedge sys_clk or negedge sys_rst_n)
 if(sys_rst_n == 1'b0)
 cnt_1ms <= 10'b0;
 else if(cnt_1ms == CNT_1MS_MAX && cnt_1us == CNT_1US_MAX)
 cnt_1ms <= 10'b0;
 else if(cnt_1us == CNT_1US_MAX)
 cnt_1ms <= cnt_1ms + 1'b1;

 //cnt_1s:1s计数器
 always@(posedge sys_clk or negedge sys_rst_n)
 if(sys_rst_n == 1'b0)
 cnt_1s <= 10'b0;
 else if(cnt_1s == CNT_1S_MAX && cnt_1ms == CNT_1MS_MAX
 && cnt_1us == CNT_1US_MAX)
 cnt_1s <= 10'b0;
 else if(cnt_1ms == CNT_1MS_MAX && cnt_1us == CNT_1US_MAX)
 cnt_1s <= cnt_1s + 1'b1;

 //cnt_1s_en:1s计数器标志信号
 always@(posedge sys_clk or negedge sys_rst_n)
 if(sys_rst_n == 1'b0)
 cnt_1s_en <= 1'b0;
 else if(cnt_1s == CNT_1S_MAX && cnt_1ms == CNT_1MS_MAX
 && cnt_1us == CNT_1US_MAX)
 cnt_1s_en <= ~cnt_1s_en;

 //led_out:输出信号连接到外部的led灯
 always@(posedge sys_clk or negedge sys_rst_n)
 if(sys_rst_n == 1'b0)
 led_out <= 1'b0;
 else if((cnt_1s_en == 1'b1 && cnt_1ms < cnt_1s) ||
 (cnt_1s_en == 1'b0 && cnt_1ms > cnt_1s))
 led_out <= 1'b0;
 else
 led_out <= 1'b1;

 endmodule


module water_led
#(
parameter CNT_MAX = 25'd24_999_999
)
(
input wire sys_clk , //系统时钟50MHz
input wire sys_rst_n , //全局复位

output wire [3:0] led_out //输出控制led灯

 );

 ////
 //\* Parameter and Internal Signal \//
 ////
 //reg define
 reg [24:0] cnt ;
 reg cnt_flag ;
 reg [3:0] led_out_reg ;

 ////
 //\* Main Code \//
 ////
 //cnt:计数器计数500ms
 always@(posedge sys_clk or negedge sys_rst_n)
 if(sys_rst_n == 1'b0)
 cnt <= 25'b0;
 else if(cnt == CNT_MAX)
 cnt <= 25'b0;
 else
 cnt <= cnt + 1'b1;

 //cnt_flag:计数器计数满500ms标志信号
 always@(posedge sys_clk or negedge sys_rst_n)
 if(sys_rst_n == 1'b0)
 cnt_flag <= 1'b0;
 else if(cnt == CNT_MAX - 1)
 cnt_flag <= 1'b1;
 else
 cnt_flag <= 1'b0;

 //led_out_reg:led循环流水
 always@(posedge sys_clk or negedge sys_rst_n)
 if(sys_rst_n == 1'b0)
 led_out_reg <= 4'b0001;
 else if(led_out_reg == 4'b1000 && cnt_flag == 1'b1)
 led_out_reg <= 4'b0001;
 else if(cnt_flag == 1'b1)
 led_out_reg <= led_out_reg << 1'b1; //左移

 assign led_out = ~led_out_reg;

 endmodule