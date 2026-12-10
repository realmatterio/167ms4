///////////////////////////////////////////////////////////////////////////////
// Copyright (c) 2011-2021 Anlogic, Inc.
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

module led_display(
    input wire 			I_clk,			//  input clock 
    input wire 			I_rst,			//  input reset
    
    output reg 			cnt_trig,		//  output count end trig
    output reg[7:0] 	disp_data		//  output [7:0] display data
);
//500ms 延时计数
	reg [24:0]delay_cnt;
    
    always@(posedge I_clk or posedge I_rst)begin
    	if(I_rst)
        	delay_cnt <= 25'd0;
        else if(delay_cnt == 25'd12_499_999)
        	delay_cnt <= 25'd0;
        else 
        	delay_cnt <= delay_cnt + 1'b1;
    end
	

	always@(posedge I_clk or posedge I_rst)begin
    	if(I_rst)
        	cnt_trig <= 1'b0;
        else if(delay_cnt == 25'd12_499_999)
        	cnt_trig <= 1'b1;
        else
        	cnt_trig <= 1'b0;
    end
    
    always@(posedge I_clk or posedge I_rst)begin
    	if(I_rst)
        	disp_data <= 9'd0;
        else if(disp_data == 9'd99)
        	disp_data <= 9'd0;
        else 
        	if(cnt_trig)
            	disp_data <= disp_data + 1'b1;
            else
            	disp_data <= disp_data;
    end 	


endmodule
