`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/13/2026 02:17:43 PM
// Design Name: 
// Module Name: cos_lookup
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


module cos_lookup #(
parameter bsize=13,
parameter mult=1000,
parameter quantization=1000
)(
  

    input [0:bsize]  din,
    output signed [0:bsize-3] dout
    );

    wire [0:bsize-3] outputs[0:quantization-1];
    genvar i;
    generate
        for(i=0;i<quantization;i=i+1)begin
            assign outputs[i]=(din>=(i*(6.283185307179586/quantization))*mult && din < ((i+1)*(6.283185307179586/quantization))*mult)? $cos((i+0.5)*(6.283185307179586/quantization))*mult:0;
        end
    endgenerate
    
    
    integer i2;
    integer i3;
    reg [0:bsize]out_moc;

    always @(*) begin
        out_moc=0;
        for (i2 = 0; i2 < quantization; i2 = i2 + 1) begin
         
            out_moc = out_moc | outputs[i2];
        
        end
    end
    assign dout=out_moc;
endmodule
