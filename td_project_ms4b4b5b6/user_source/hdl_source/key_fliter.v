/*

description:
按键消抖模块，20ms延时  
	
*/

module key_fliter (
	input wire 	I_clk,		//  input clock
    input wire 	I_rst,		//  input reset
    input wire 	key,		//  input key
    
    output 		key_pulse	//  output key pulse
);
 
	parameter N = 1;
    
    reg     [N-1:0]   key_I_rst_pre;       
    reg     [N-1:0]   key_I_rst;           
 
    wire    [N-1:0]   key_edge;
    reg     [N-1:0]   key_sec_pre;     
    reg     [N-1:0]   key_sec;            
 
	always@(posedge I_clk  or  posedge I_rst)begin
    	if (I_rst) begin
    		key_I_rst <= {N{1'b1}};             
    		key_I_rst_pre <= {N{1'b1}};
        end
        else begin
            key_I_rst <= key;                   
            key_I_rst_pre <= key_I_rst;         
        end    
    end
 
	assign  key_edge = key_I_rst_pre & (~key_I_rst);
 
        reg	[24:0]	  cnt;               
 
        //产生20ms延时
    always@(posedge I_clk or posedge I_rst)begin
    	if(I_rst)
            cnt <= 25'd0;
        else if(key_edge)
            cnt <= 25'd0;
        else
            cnt <= cnt + 1'b1;
    end  
 
         
 

	always@(posedge I_clk  or  posedge I_rst)begin
    	if (I_rst) 
          	key_sec <= {N{1'b1}};                
      	else if (cnt==25'd49_9999)
          	key_sec <= key;  
   	end
	always@(posedge I_clk  or  posedge I_rst)begin
      	if (I_rst)
          	key_sec_pre <= {N{1'b1}};
      	else                   
          	key_sec_pre <= key_sec;             
  		end    
            
	assign  key_pulse = key_sec_pre & (~key_sec);     
 
endmodule
