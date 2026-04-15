`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/14/2026 12:58:16 PM
// Design Name: 
// Module Name: digital_top
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////



module digital_top#(
parameter real sample_freq=48000,//in Hertz
parameter real data_div=2,//how much to divide the sample frequency for data sampling(min value is 2)
parameter real tx_rate=1500,//data frequency in bps
parameter real center_frequency=10000,//center frequency in Hz

//computation of carriers
parameter real f1=center_frequency-(tx_rate/4.0)*1.317,
parameter real f2=center_frequency+(tx_rate/4.0)*1.317,
//
parameter real shiftera=((f1/sample_freq)*(6.28318530718))*1000,
parameter real shifterb=((f2/sample_freq)*(6.28318530718))*1000,
//

//bessel filter calculation
parameter real data_freq=sample_freq/data_div,
//
parameter real dcountmax=data_freq/tx_rate,
//
parameter real filter_f=tx_rate*0.4,
parameter real omega=6.28318530718*(filter_f/data_freq),
parameter real K=$tan(omega/2.0),
parameter real t1=2.73205080757,
parameter real d= K*K + K*t1 + 1.0,

parameter real b0_t=1.0/d,
parameter real b1_t=2.0/d,
parameter real b2_t=1.0/d,

parameter real a1_temp = (2.0 * K * K - 2.0) / d,
parameter real a2_temp = (K * K - K * t1 + 1.0) / d,

parameter real dc_gain = (b0_t + b1_t + b2_t) /(1.0 + a1_temp + a2_temp),

parameter real scale = (1.0 / dc_gain),


//
parameter real b0=(b0_t*scale)*1000,
parameter real fwd2=(b1_t*scale)*1000,
parameter real fwd1=(b2_t*scale)*1000,
//
parameter real bkwd1=(a2_temp)*1000,
parameter real bkwd2=(a1_temp)*1000,
//




parameter reg_size=50

)(
input [0:7]in,
input clk,rst,drst,

input [0:7]address,
output [0:7]data,
output d_clocked
    );
    
    wire [0:15]out_word;
    wire [0:1]chars;
    wire lf_clock;
    bin_logic logic(.lf_clock(lf_clock),.fwd1(fwd1),.fwd2(fwd2),.bkwd1(bkwd1),.bkwd2(bkwd2),.b0(b0)
    ,.in(in),.shiftera(shiftera),.shifterb(shifterb),.count_max(dcountmax),.out_word(out_word),.valid_chars(chars)
    ,.clk(clk),.rst(rst)
    );
    
    reg [0:7]data_string[0:reg_size];
    
    reg [0:7]counter;
    assign d_clocked=(counter==reg_size);
    wire [0:7] dcounter;
    assign dcounter=(counter+1>=reg_size)?counter:counter+1;
    wire [0:7] dcounter2;
    assign dcounter2=(counter+2>=reg_size)?counter:counter+2;
    assign data=data_string[address];
    
    integer i;
    always @(posedge lf_clock or negedge rst)begin
        if(!rst)begin
            counter<=0;
            for (i = 0; i <= reg_size; i = i + 1) begin
                data_string[i] <= 0;
            end
        end else begin
            if(drst)begin
                counter<=0;
            end else begin 
                if(chars==1)begin 
                    counter<=dcounter;
                    data_string[counter]<=out_word[8:15];
                end else if(chars==2)begin
                    counter<=dcounter2;
                    data_string[counter]<=out_word[0:7];
                    data_string[counter+1]<=out_word[8:15];
                end
            end
        end
    end
 
    

endmodule
