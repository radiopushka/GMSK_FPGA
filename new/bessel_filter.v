`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/13/2026 03:05:25 PM
// Design Name: 
// Module Name: bessel_filter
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


module bessel_filter(
input signed [0:10] fwd1, fwd2, bkwd1, bkwd2, b0,
input signed [0:38] in,
output signed [0:38] out,
input clk, rst
);

reg signed [0:38] ring_in1, ring_in2, ring_out1, ring_out2;
wire signed [0:38] output_v;
wire signed [0:52] output_t;  // 53 bits for safe summation

always @(posedge clk or negedge rst) begin
    if (!rst) begin
        ring_in1 <= 0; ring_in2 <= 0;
        ring_out1 <= 0; ring_out2 <= 0;
    end else begin
        ring_in1 <= in;
        ring_in2 <= ring_in1;
        ring_out1 <= output_v;
        ring_out2 <= ring_out1;
    end
end

wire signed [0:49] rmult1 = ring_in1 * fwd2;
wire signed [0:49] rmult2 = ring_in2 * fwd1;
wire signed [0:49] omult1 = ring_out1 * bkwd2;
wire signed [0:49] omult2 = ring_out2 * bkwd1;
wire signed [0:49] bmult  = in * b0;

// Extend to 53 bits before summing to avoid overflow
assign output_t = {{3{rmult1[0]}}, rmult1} + {{3{rmult2[0]}}, rmult2}
                - {{3{omult1[0]}}, omult1} - {{3{omult2[0]}}, omult2}
                + {{3{bmult[0]}}, bmult};

// Keep top 39 bits of the 53-bit sum (discard 14 LSBs)
// This gives consistent scaling without extra shift
assign output_v = output_t[0:38];
assign out = {output_v,10'b0};

endmodule