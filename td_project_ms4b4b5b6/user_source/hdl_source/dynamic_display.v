///////////////////////////////////////////////////////////////////////////////
// Copyright (c) 2011-2021 Anlogic, Inc.
// All Right Reserved.
///////////////////////////////////////////////////////////////////////////////
//
//
//   Vendor : Anlogic
//   Version : 1.0
//   Description : 数码管显示，动态切换时间1ms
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

module dynamic_display(
    input wire 			I_clk,		//  input clock
    input wire 			I_rst,		//  input reset
    input wire [7:0]	seg0,		//  input [7:0] led data
    input wire [7:0]	seg1,		//  input [7:0] led_data
                
    output reg [7:0] led_seg,	//  output [7:0]led display data
    output wire  		led_c0,		//  output led display enable
    output wire  		led_c1		//  output led display enable
    
);

//动态切换时间1ms,频率

    reg [24:0] div_cnt;
    reg [1:0]  sel_led;
    reg [3:0]  disp_data_tmp;
    reg [1:0]  led_switch;
    reg        led_switch_trig;
    
	always@(posedge I_clk or posedge I_rst)begin
    	if(I_rst)
        	div_cnt <= 25'd0;
        else if(div_cnt == 25'd24_999)
        	div_cnt <= 25'd0;
        else
        	div_cnt <= div_cnt + 1'b1;
    end
    
    
    always@(posedge I_clk or posedge I_rst)begin
    	if(I_rst)
        	led_switch_trig <= 1'b0;
        else if(div_cnt == 25'd24_999)
        	led_switch_trig <= 1'b1;
        else
        	led_switch_trig <= 1'b0;
    end
    
    always@(posedge I_clk or posedge I_rst)begin
    	if(I_rst)begin
        	sel_led <= 2'b01;
            led_switch <= 2'b00;
        end
        else if(led_switch_trig)begin
			 if(sel_led == 2'b10)begin
        		sel_led <= 2'b01;
            	led_switch <= 2'b01;
       		end
            else begin
        		sel_led <= sel_led << 1; 
        		led_switch <= led_switch << 1;
            end
        end
        else begin
        	sel_led <= sel_led; 
        	led_switch <= led_switch;
        end       	
    end
    
	    
    always@(*)begin
    	case(sel_led)
					2'b01:led_seg = seg1;
					2'b10:led_seg = seg0;
					default:led_seg = 8'b0000_0000;
        endcase	
    end
    
    assign led_c0 = led_switch[0];
    assign led_c1 = led_switch[1]; 

endmodule
