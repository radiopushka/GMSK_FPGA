`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/13/2026 09:04:46 PM
// Design Name: 
// Module Name: bin_logic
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


module bin_logic(
input signed [0:10]fwd1,fwd2,bkwd1,bkwd2,b0,
input [0:7]in,
input [0:13] shiftera,shifterb,
input [0:31] count_max,

output [0:15] out_word,
output [0:1] valid_chars,
output wire lf_clock,

input clk,
input rst
    );
    
wire cbit;
reg ccbit;
reg cccbit;

reg [0:31] local_count;
reg [0:15] frame;
reg frame_valid;

wire [0:1]sum;


frame_converter conv(.clk(lf_clock),.rst(rst),.frame_ready(frame_valid),.frame(frame),.out_word(out_word),.valid_chars(valid_chars));
demodulator demod(.in(in),.averaging(count_max),.bit(cbit),.rst(rst),.clk(clk),.shiftera(shiftera),.shifterb(shifterb),.fwd1(fwd1),.fwd2(fwd2),.bkwd1(bkwd1),.bkwd2(bkwd2),.b0(b0),.sclock(lf_clock));

assign sum={1'b0,cbit}+{1'b0,ccbit}+{1'b0,cccbit};

always @(posedge lf_clock or negedge rst)begin
    ccbit<=(rst)?cbit:0;
    cccbit<=(rst)?ccbit:0;
    
    if(!rst)begin
        local_count<=0;
        frame <=0;
        frame_valid<=0;
    end else begin 
        if(local_count >= count_max)begin
            local_count <=0;
            frame <= {frame[1:15],sum>=2};
            frame_valid<=1;
        end else if((cbit^ccbit)&((ccbit&cccbit)|((~ccbit)&(~cccbit)))) begin 
            local_count = count_max[0:30];
            frame_valid<=0;
        end else begin 
            local_count<=local_count+1;
            frame_valid<=0;
        end
    end
end

endmodule
