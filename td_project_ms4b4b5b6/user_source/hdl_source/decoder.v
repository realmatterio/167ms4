///////////////////////////////////////////////////////////////////////////////
// Copyright (c) 2011-2021 Anlogic, Inc.
// All Right Reserved.
///////////////////////////////////////////////////////////////////////////////
//
//
//   Vendor : Anlogic
//   Version : 1.0
//   Description : 数码管译码器 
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

module decoder(
    input  wire 			I_clk,		//  input clock
    input  wire 			I_rst,		//  input reset
    input  wire 			valid,		//  input decoder enable 
    input  wire [3:0] 	data_in,	//  input [3:0] BCD data
    
    output reg  [7:0]	seg			//  output [7:0]led data
);

    always@(posedge I_clk or posedge I_rst)begin
    	if(I_rst)
        	seg <= 8'b00000011;
        else
        	if(valid)
            	begin
					case(data_in)
        				4'd0: seg <= 8'b00000011;
        				4'd1: seg <= 8'b10011111;
        				4'd2: seg <= 8'b00100101;
        				4'd3: seg <= 8'b00001101;
        				4'd4: seg <= 8'b10011001;
        				4'd5: seg <= 8'b01001001;
        				4'd6: seg <= 8'b01000001;
        				4'd7: seg <= 8'b00011111;
        				4'd8: seg <= 8'b00000001;
        				4'd9: seg <= 8'b00001001;
					endcase
                end
            else
            	seg <= seg;
    end
	


endmodule
