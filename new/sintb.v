`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/13/2026 01:33:57 PM
// Design Name: 
// Module Name: sintb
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


module sintb(

    );
    reg [0:13]din=(3.14)*1000;
    wire [0:10]dout;
    sin_lookup sinmod(din,dout);
    initial begin
        din=(3.14)*1000;
        #10
        din=(3.14/2)*1000;
        #10
        din=((3*3.14)/2.0)*1000;
        #10
        din=(2*3.14)*1000;
        #10
        din=0;
        
    
    end
endmodule
