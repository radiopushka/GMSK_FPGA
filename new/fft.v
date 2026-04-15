`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: Vostok Telekom
// Engineer: Ivan Nikitin
// 
// Create Date: 04/13/2026 02:35:51 PM
// Design Name: 
// Module Name: fft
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


module fft(
input [0:7] din,
input [0:13] shifter,
output [0:38] amp
    );

wire signed [0:10] sin_val;
wire signed [0:10] cos_val;

cos_lookup cosv(shifter,cos_val);
sin_lookup sinv(shifter,sin_val);

wire signed [0:18]side1;
assign side1 = sin_val*din;
wire signed [0:18]side2;
assign side2 = cos_val*din;


assign amp = ({1'b0,side1*side1}) + ({1'b0,side2*side2});


endmodule
