`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Vostok Telekom
// Engineer: Ivan Nikitin
// 
// Create Date: 04/13/2026 10:22:46 PM
// Design Name: 
// Module Name: frame_converter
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


module frame_converter(
input clk,rst,
input frame_ready,
input [0:15] frame,

output [0:15] out_word,
output [0:1] valid_chars
    );
wire [0:7] char1;
wire [0:7] char2;
assign char1=frame[0:7];
assign char2=frame[8:15];

reg [0:11] bit_count;
wire [0:11] bit_count_next;
wire [0:11] bit_count_plus;
assign bit_count_plus=bit_count+1;
assign bit_count_next = (bit_count_plus >= 1600)? 16 : bit_count_plus;
reg signed [0:8] packet_size;

reg [0:15] output_chars;
reg [0:1] output_d;

assign out_word = output_chars;
assign valid_chars = output_d;

always @(posedge clk or negedge rst)begin
    if(!rst)begin
        bit_count<=0;
        packet_size<=0;
        output_chars<=0;
        output_d<=0;
    end else begin
        if(frame_ready) begin
            if((char1==~char2)&&packet_size==-1&&bit_count >= 16)begin 
                bit_count <=1;
                packet_size<={1'b0,char2};
                output_d <= 0;
            end else if((char1==8'hAA && char2==8'h55)&&packet_size==0)begin
                bit_count <=1;
                packet_size<=-1;
                output_d <= 0;
            end else if(bit_count % 16 ==0)begin 
                
                bit_count <= bit_count_next;
               
                
                if(packet_size == 1)begin
                    packet_size <=0;
                    output_chars <= {8'd0,char2};
                    output_d<=1;
                end else if(packet_size > 0) begin
                    packet_size <= packet_size - 2;
                    output_chars <= {char1,char2};
                    output_d <= 2;
                end else begin
                    packet_size <=0;
                    output_d <= 0;
                end
                
            end else begin 
                output_d <= 0;
                bit_count<=bit_count_next;
            end
        end
    end
end
endmodule
