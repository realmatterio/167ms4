///////////////////////////////////////////////////////////////////////////////
// Copyright (c) 2011-2021 Anlogic, Inc.
// All Right Reserved.
///////////////////////////////////////////////////////////////////////////////
//
//
//   Vendor : Anlogic
//   Version : 1.0
//   Description : 2位BCD译码器，分别输出个位，十位，百位 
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


module BCD_decoder(

    input wire  I_clk,	 		
    input wire  I_rst,			
    input wire  BCD_valid, 
    input wire  [7:0] bin,		
                
    output wire [3:0] num_2,	
    output wire [3:0] num_1,	
    output wire [3:0] num_0,	
    output wire  done     		
);

	localparam S0_IDLE    = 0;
	localparam S1_SHIFT   = 1;
	localparam S2_ADD     = 2;
	localparam S3_FINISH  = 4;
	
   reg [11:0]	 bcd;
   reg [3:0]  fsm;
   reg [3:0]  cnt_shift;      
   reg [7:0]  bin_buf;
   reg [11:0] bcd_buf;
   reg 			 start;
    
    
    always@(posedge I_clk or posedge I_rst)begin
    	if(I_rst)
        	start <= 1'b0;
        else 
        	start <= BCD_valid;
    end

	assign done = (fsm == S3_FINISH);

	always@(posedge I_clk) begin
    	if(I_rst) begin
        	fsm <= S0_IDLE;
        	cnt_shift <= 4'h0;
        	bcd_buf <= 12'h0;
        	bin_buf <= 8'h0;
        	bcd <= 12'h0;
    	end
    	else begin
    	    case(fsm)
    	        S0_IDLE: begin
    	            if(start) begin
    	                fsm <= S1_SHIFT;
    	                bin_buf <= bin;
    	                cnt_shift <= 'h0;
    	                bcd_buf <= 'h0;
    	            end
    	        end
    	        
    	        //移位操作
    	        S1_SHIFT: begin
    	            if(cnt_shift != 8) begin
    	                cnt_shift <= cnt_shift + 1;
    	                {bcd_buf, bin_buf} <= {bcd_buf, bin_buf} << 1;
    	                fsm <= S2_ADD;
    	            end
    	            else 
    	                fsm <= S3_FINISH;
    	        end
    	        
    	        //加3操作
    	        S2_ADD: begin
    	            if(cnt_shift != 8) begin
    	                fsm <= S1_SHIFT;
    	                if(bcd_buf[11:8] > 4)
    	                    bcd_buf[11:8] <= bcd_buf[11:8] + 'd3;
    	                if(bcd_buf[7:4] > 4)
    	                    bcd_buf[7:4] <= bcd_buf[7:4] + 'd3;
    	                if(bcd_buf[3:0] > 4)
    	                    bcd_buf[3:0] <= bcd_buf[3:0] + 'd3;
    	            end
    	            else begin
    	                fsm <= S3_FINISH;
    	                bcd <= bcd_buf;
    	            end
    	        end
                
    	        //完成
    	        S3_FINISH: begin
    	            fsm <= S0_IDLE;
    	            bin_buf <= 'h0;
    	            cnt_shift <= 'h0;
    	            bcd_buf <= 'h0;
    	        end
    	    endcase
    	end
	end

    assign num_0 = bcd[3:0];
    assign num_1 = bcd[7:4];
    assign num_2 = bcd[11:8];
    
endmodule
